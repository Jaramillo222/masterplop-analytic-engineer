-- 00_perfilado.sql
-- Consultas exploratorias que usé para detectar los problemas de calidad de datos
-- Las secciones 1 a 8 se ejecutan sobre los datos crudos.
-- Las secciones 9 y 10 validan el resultado y requieren haber ejecutado 01_limpieza.sql.

CREATE OR REPLACE VIEW raw_transac AS
SELECT * FROM read_csv_auto('C:/Users/Michael/Documents/PruebaTrabajo/data/raw/db_transac.csv');

CREATE OR REPLACE VIEW raw_mcg AS
SELECT * FROM read_xlsx('C:/Users/Michael/Documents/PruebaTrabajo/data/raw/mcg_list.xlsx');


-- 1. Tipo de producto: ¿cuántas variantes de escritura hay?
SELECT product_type, COUNT(*) AS filas
FROM raw_transac
GROUP BY 1
ORDER BY 2 DESC;


-- 2. Agrupación de países: variantes con tildes, espacios o idioma distinto.
SELECT 'tarjeta' AS origen, ctry_card AS pais, COUNT(*) AS filas
FROM raw_transac GROUP BY 1, 2
UNION ALL
SELECT 'comercio', ctry_mrch, COUNT(*)
FROM raw_transac GROUP BY 1, 2
ORDER BY pais, origen;


-- 3. Fechas: ¿cuántos formatos distintos llegan?
SELECT CASE WHEN prch_date LIKE '%/%' THEN 'dd/mm/aaaa'
            WHEN prch_date LIKE '%-%' THEN 'dd-mm-aaaa'
            ELSE 'otro' END AS formato,
       COUNT(*) AS filas
FROM raw_transac
GROUP BY 1
ORDER BY 2 DESC;


-- 4. Horas: ¿llegan con dos puntos (hh:mm) o con punto (hh.mm)?
SELECT CASE WHEN prch_time LIKE '%.%' THEN 'con punto (hh.mm)'
            WHEN prch_time LIKE '%:%' THEN 'con dos puntos (hh:mm)'
            ELSE 'otro' END AS formato,
       COUNT(*) AS filas
FROM raw_transac
GROUP BY 1
ORDER BY 2 DESC;


-- 5. Montos: rango, negativos, ceros y nulos.
SELECT MIN(amt) AS minimo,
       MAX(amt) AS maximo,
       COUNT(*) FILTER (WHERE amt < 0)      AS negativos,
       COUNT(*) FILTER (WHERE amt = 0)      AS ceros,
       COUNT(*) FILTER (WHERE amt IS NULL)  AS nulos,
       ROUND(100.0 * COUNT(*) FILTER (WHERE amt < 0) / COUNT(*), 2) AS pct_negativos,
       COUNT(*) AS total_filas
FROM raw_transac;


-- 6. Categorías: ¿hay mcg_id en las transacciones que no existan en el maestro?
SELECT t.mcg_id, COUNT(*) AS filas
FROM raw_transac t
LEFT JOIN raw_mcg m ON t.mcg_id = m.mcg
WHERE m.mcg IS NULL
GROUP BY 1
ORDER BY 2 DESC;


-- 7. JOIN con el maestro: el número de filas no debe cambiar
--    (si cambia, el maestro tiene códigos repetidos y el JOIN duplica transacciones).
SELECT (SELECT COUNT(*) FROM raw_transac) AS filas_antes,
       (SELECT COUNT(*) FROM raw_transac t
          LEFT JOIN raw_mcg m ON t.mcg_id = m.mcg) AS filas_despues,
       (SELECT COUNT(*) FROM (SELECT mcg FROM raw_mcg
                              GROUP BY mcg HAVING COUNT(*) > 1)) AS codigos_repetidos_maestro;


-- 8. Duplicados exactos, sirve para poder verificar que no se cuente con duplicados
SELECT (SELECT COUNT(*) FROM raw_transac)
     - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM raw_transac)) AS filas_duplicadas;


-- ===== Validación después de la limpieza (requiere 01_limpieza.sql) =====

-- 9. is_xb (compra internacional) vs. países: si fuera confiable,
--    is_xb = 1 debería coincidir siempre con país tarjeta <> país comercio.
SELECT is_xb,
       ctry_card <> ctry_mrch AS paises_distintos,
       COUNT(*) AS filas
FROM clean
GROUP BY 1, 2
ORDER BY 1, 2;


-- 10. Resultado de la limpieza: periodo cubierto, fechas nulas y tipos sin clasificar.
SELECT MIN(prch_date) AS fecha_min,
       MAX(prch_date) AS fecha_max,
       COUNT(*) FILTER (WHERE prch_date IS NULL)      AS fechas_nulas,
       COUNT(*) FILTER (WHERE product_type = 'REVISAR') AS tipos_sin_clasificar,
       COUNT(*) AS filas_clean
FROM clean;
