-- 04_exportar_clean.sql
-- Exporta la vista "clean" a CSV para usarla como fuente en Tableau Desktop.
-- Requiere haber ejecutado 01_limpieza.sql en la misma conexión.
-- Si se ejecuta en otra PC, se debe cambiar la ruta y crear antes la carpeta data/clean/.

COPY (SELECT * FROM clean)
TO 'C:/Users/Michael/Documents/PruebaTrabajo/data/clean/clean.csv' (HEADER, DELIMITER ',');