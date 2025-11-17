
 -- Cantidad de países por moneda
WITH PaisesMoneda AS (
    SELECT 
        IdMoneda,
        COUNT(*) AS CantPaises
    FROM Pais
    GROUP BY IdMoneda
),
-- Última fecha por moneda
UltimoCambio AS (
    SELECT 
        IdMoneda,
        MAX(Fecha) AS UltimaFecha
    FROM CambioMoneda
    GROUP BY IdMoneda
),
 -- Último cambio, promedio 30 días y rango (max - min) en esos 30 días
DatosCambio AS (
SELECT 
  u.IdMoneda,
  u.UltimaFecha,
  MAX(CASE WHEN c.Fecha = u.UltimaFecha THEN c.Cambio END) AS UltimoCambio,
  AVG(CASE WHEN c.Fecha BETWEEN DATEADD(DAY,-30,u.UltimaFecha) AND u.UltimaFecha THEN c.Cambio 
      END) AS Promedio30,
  (MAX(CASE WHEN c.Fecha BETWEEN DATEADD(DAY,-30,u.UltimaFecha) AND u.UltimaFecha THEN c.Cambio END)
    - MIN(CASE WHEN c.Fecha BETWEEN DATEADD(DAY,-30,u.UltimaFecha) AND u.UltimaFecha THEN c.Cambio 
		END)) 
	AS Rango30
    FROM UltimoCambio u
    JOIN CambioMoneda c ON c.IdMoneda = u.IdMoneda
    GROUP BY u.IdMoneda, u.UltimaFecha
)
SELECT 
    m.Moneda,
    m.Sigla,
    ISNULL(p.CantPaises,0) AS TotalPaises,
    d.UltimaFecha AS UltimaFechaCambio,
    d.UltimoCambio AS UltimoValorCambio,
    d.Promedio30 AS PromedioUltimos30Dias,
    CASE 
        WHEN d.Rango30 IS NULL THEN 'Estable'
        WHEN d.Rango30 < 5      THEN 'Baja'
        WHEN d.Rango30 < 20     THEN 'Media'
        ELSE 'Alta'
    END AS Volatilidad,
    RANK() OVER (ORDER BY ISNULL(p.CantPaises,0) DESC) AS RankingUso
FROM Moneda m
LEFT JOIN PaisesMoneda p ON p.IdMoneda = m.Id
LEFT JOIN DatosCambio d   ON d.IdMoneda = m.Id
ORDER BY RankingUso, m.Moneda;
