# AI Log – Desafío Analytic Engineer (Masterplop)

**Herramienta:** Claude (Anthropic), como asistente de análisis y desarrollo.

**Cómo la usé:** para acelerar tareas técnicas (consultas SQL, estructuración para la construcción de los dashboards, diagnóstico de errores y documentación). Las reglas de negocio, las interpretaciones de los KPI y la validación de las cifras las definí y revisé yo.

Registro solo los prompts importantes, resumidos.

## Prompts importantes

| # | Etapa | Prompt (resumido) | Qué aportó la IA | Qué decidí o validé yo |
|---|---|---|---|---|
| 1 | Planificación | "Quiero que me ayudes a entender esta documentación y las principales reglas que encuentres en ella. Además, ayúdame a estructurar en carpetas cómo lo voy a entregar." | Mejoró el plan de trabajo que yo ya tenía, me ayudó a ver las reglas del desafío desde otras perspectivas. | Corregí la estructura propuesta. Elegí DuckDB para el SQL, Tableau como dashboard principal y Power BI como complementario. |
| 2 | Calidad de datos | "¿Qué problemas de calidad tiene el CSV? Además, revisa los SQL que tengo en esta carpeta y recomiéndame en qué puedo mejorarlos o qué otras consultas puedo realizar." | Identificó los problemas del CSV y recomendó mejoras y consultas adicionales para el perfilado (`sql/00_perfilado.sql`). | Revisé cada hallazgo en los datos y elegí qué recomendaciones aplicar antes de definir las reglas. |
| 3 | Limpieza | "Ayúdame a estructurar un plan de limpieza para los datos." | Plan de limpieza, con la recomendación de dejar todo en una sola vista `clean` (`sql/01_limpieza.sql`). | Decidí excluir los montos negativos, conservar el `mcg_id` 35 como "Sin categoria" y unificar países y tipos de producto. Validé que el JOIN no duplica filas. |
| 4 | Dashboard de Tableau | "Según estos requerimientos, hazme un prototipo en HTML con todo lo que se puede realizar en Tableau Desktop, para construirlo en Tableau Desktop." | Prototipo en HTML del dashboard; después, ajustes al libro en varias iteraciones. | Usé el prototipo como base para el libro y los dashboards, revisé cada versión en Tableau Desktop y comparé las cifras con el SQL. |
| 5 | Publicación | "Tableau Public da un error interno al abrir el dashboard; encuentra la causa." | Aisló el problema probando cada hoja y cada dashboard en el servidor: nombres de hoja con "%" y las acciones de clic que cambiaban el Trimestre. | Aprobé los cambios y comprobé el enlace público sin iniciar sesión. |
| 6 | Dashboard de Power BI | "Hazme un prototipo en HTML con los componentes de Power BI, igual que el de Tableau." | Prototipo en HTML; después, el modelo en el `.pbip` con medidas DAX, barra de filtros, tarjetas y textos calculados. | Usé el prototipo como base, revisé el resultado en Power BI Desktop y pedí los ajustes de formato. |
| 7 | Documentación | "Haz el README entendible." | Redacción y estructura del README. | Revisé y ajusté el contenido. |

## Cómo validé el trabajo de la IA

- Las cifras de los dashboards coinciden con las calculadas en SQL (`data/kpis/`).
- Revisé visualmente cada versión en Tableau Desktop y en Power BI Desktop.
- Abrí el enlace de Tableau Public como visitante externo para confirmar que carga y que el clic en el mapa funciona.
