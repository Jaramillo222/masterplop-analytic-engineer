-- 02_kpis.sql
-- KPI 1 a 5. Requiere haber ejecutado 01_limpieza.sql.

-- KPI 1: tarjetas activas (distintas) por trimestre y tipo de producto.
-- Archivo: kpi1_volumen.csv
SELECT quarter(prch_date) AS trimestre,
       product_type,
       COUNT(DISTINCT card_id) AS tarjetas
FROM clean
GROUP BY 1, 2
ORDER BY 1, 2;

-- KPI 2: gasto promedio por tarjeta de crédito por trimestre
-- (gasto total / tarjetas distintas del trimestre).
-- Archivo: kpi2_ticket_trimestral.csv
SELECT quarter(prch_date) AS trimestre,
       ROUND(SUM(amt) / COUNT(DISTINCT card_id), 2) AS gasto_prom_por_tarjeta
FROM clean
WHERE product_type = 'Credito'
GROUP BY 1
ORDER BY 1;

-- KPI 3: monto promedio por transacción, por producto de crédito,
-- en tarjetas emitidas en Sudamérica (país de la tarjeta).
-- Archivo: kpi3_ticket_regional.csv
SELECT product_name,
       ROUND(AVG(amt), 2) AS monto_prom
FROM clean
WHERE product_type = 'Credito'
  AND ctry_card IN ('Argentina','Bolivia','Brazil','Chile','Colombia',
                    'Ecuador','Paraguay','Peru','Uruguay')
GROUP BY 1
ORDER BY 1;

-- KPI 4: top 10 categorías de comercio por % del gasto total.
-- El total incluye 'Sin categoria'.
-- Archivo: kpi4_top_comercios.csv
SELECT mcg_name,
       ROUND(100 * SUM(amt) / SUM(SUM(amt)) OVER (), 2) AS pct_gasto
FROM clean
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10;

-- KPI 5: % del gasto pagado con contactless por país del comercio.
-- Archivo: kpi5_contactless_pais.csv
SELECT ctry_mrch AS pais,
       ROUND(100 * SUM(amt) FILTER (WHERE is_contactless = 1) / SUM(amt), 2) AS pct_contactless
FROM clean
GROUP BY 1
ORDER BY 2 DESC;
