-- 01_limpieza.sql
-- Preparamos la data
-- y creamos la vista "clean", que es la base de todos los KPI.
-- Nota: Si se llega a ejecutar esto en otra PC, cambiar la ruta de las dos líneas dentro del FROM / LEFT JOIN.

-- Se agrupan países, se quita tildes y espacios.
CREATE OR REPLACE MACRO norm_pais(p) AS
  CASE WHEN lower(trim(strip_accents(p))) = 'brasil' THEN 'Brazil'
       ELSE trim(strip_accents(p)) END;

CREATE OR REPLACE VIEW clean AS
SELECT
  t.card_id,
  t.product_name,
  -- Se realiza agrupacion del tipo de producto en los valores: Credito y Debito.
  -- Adicional si se encuentra otro valor, queda como 'REVISAR' para detectarlo.
  CASE lower(strip_accents(trim(t.product_type)))
    WHEN 'credit'  THEN 'Credito'
    WHEN 'credito' THEN 'Credito'
    WHEN 'debit'   THEN 'Debito'
    WHEN 'debito'  THEN 'Debito'
    ELSE 'REVISAR' END AS product_type,
  t.amt,
  t.is_xb,
  t.is_contactless,
  -- La fecha llega en dos formatos (dd/mm/aaaa y dd-mm-aaaa): se prueba uno y luego el otro.
  COALESCE(try_strptime(t.prch_date, '%d/%m/%Y'),
           try_strptime(t.prch_date, '%d-%m-%Y'))::DATE AS prch_date,
  -- La hora llega a veces con puntom aca se cambia por los dos puntos.
  replace(t.prch_time, '.', ':')::TIME AS prch_time,
  norm_pais(t.ctry_card) AS ctry_card,
  norm_pais(t.ctry_mrch) AS ctry_mrch,
  t.mrch,
  t.mcg_id,
  -- El mcg_id 35 no existe en el maestro: se conserva como 'Sin categoria' para no perder gasto.
  COALESCE(m.mcg_name, 'Sin categoria') AS mcg_name
FROM read_csv_auto('C:/Users/Michael/Documents/PruebaTrabajo/data/raw/db_transac.csv') t
LEFT JOIN read_xlsx('C:/Users/Michael/Documents/PruebaTrabajo/data/raw/mcg_list.xlsx') m
  ON t.mcg_id = m.mcg
-- Se excluyen los montos negativos por considerarse inválidos.
WHERE t.amt > 0;

