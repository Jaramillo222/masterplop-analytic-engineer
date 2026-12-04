-- 03_cashback.sql
-- Costo de la campaña de cashback de mayo 2024.
-- Regla: 7% del gasto en el exterior de tarjetas de crédito chilenas,
-- con tope de 50 USD por tarjeta.
-- Requiere haber ejecutado 01_limpieza.sql.
-- Archivo: kpi6_cashback_mayo2024.csv

WITH por_tarjeta AS (
  -- Gasto en el exterior de cada tarjeta en mayo 2024.
  SELECT card_id,
         SUM(amt) AS gasto_exterior
  FROM clean
  WHERE product_type = 'Credito'
    AND ctry_card = 'Chile'
    AND ctry_mrch <> 'Chile'
    AND prch_date >= DATE '2024-05-01'
    AND prch_date <  DATE '2024-06-01'
  GROUP BY card_id
),
premio AS (
  -- Cashback por tarjeta, sin tope y con tope.
  SELECT card_id,
         0.07 * gasto_exterior AS cashback_sin_tope,
         LEAST(0.07 * gasto_exterior, 50) AS cashback
  FROM por_tarjeta
)
SELECT COUNT(*) AS tarjetas_impactadas,
       COUNT(*) FILTER (WHERE cashback_sin_tope > 50) AS tarjetas_con_tope,
       ROUND(SUM(cashback), 2) AS costo_total,
       ROUND(SUM(cashback_sin_tope), 2) AS costo_sin_tope
FROM premio;
