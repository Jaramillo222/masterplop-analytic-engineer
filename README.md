# Desafío Analytic Engineer – Masterplop

## Finalidad

Masterplop es una empresa de servicios financieros que opera tarjetas en varios países. Sus gerentes necesitan entender mejor sus números para gestionar el negocio y tomar decisiones basadas en datos. En este proyecto:

1. Se calculan cinco indicadores clave: volumen, ticket trimestral, ticket regional, top comercios y adopción contactless.
2. Se responde el reto principal: cuánto costó el cashback de la campaña de mayo 2024 y a cuántas tarjetas impactó.
3. Se presentan los resultados en un dashboard con los colores de la marca, para discutirlos con la gerencia.

**Dashboard principal (Tableau Public):** https://public.tableau.com/app/profile/prueba.prueba7443/viz/masterplop/Masterplop

**Dashboard complementario (Power BI):** `dashboard/powerbi/pbip/masterplop.pbip`, con una vista en PDF en `dashboard/powerbi/masterplop_powerbi.pdf` (ver [Dashboard de Power BI](#dashboard-de-power-bi)).

## Respuestas a las preguntas del desafío

### Reto principal: campaña de cashback de mayo 2024

**¿Cuál es el costo total del cashback para Masterplop?**
**178,608.19 USD.** Sin el tope de 50 USD por tarjeta habría costado 512,906.23 USD: el tope reduce el costo en unos 334,298 USD (65%).

**¿A cuántas tarjetas impactó realmente?**
A **4,029 tarjetas** de crédito chilenas que compraron en comercios fuera de Chile en mayo 2024. De ellas, 2,681 (67%) alcanzan el tope: dos de cada tres.

### Indicadores clave

**Volumen: ¿cuántas tarjetas de cada tipo hicieron transacciones en cada trimestre?**
Tarjetas distintas con al menos una transacción.

| Trimestre | Crédito | Débito |
|---|---|---|
| Q1 | 46,747 | 8,224 |
| Q2 | 51,037 | 8,960 |

**Ticket trimestral: ¿cuánto gasta en promedio cada tarjeta de crédito por trimestre?**
Gasto total del trimestre / tarjetas de crédito distintas del trimestre.

| Trimestre | USD |
|---|---|
| Q1 | 3,232.46 |
| Q2 | 5,024.57 |

**Ticket regional: ¿cuál es el monto promedio por transacción de las tarjetas de crédito en Sudamérica, por producto?**
Sudamérica se filtra por el **país de la tarjeta**, porque el indicador describe a los clientes de la región.

| Producto | USD |
|---|---|
| P1 | 67.72 |
| P2 | 118.46 |
| P3 | 187.15 |
| P4 | 593.29 |
| P5 | 1,010.47 |

**Top comercios: ¿qué 10 categorías concentran más gasto?**
Porcentaje sobre el gasto total, que incluye "Sin categoria".

| # | Categoría | % del gasto |
|---|---|---|
| 1 | Groceries and Supermarkets | 22.16% |
| 2 | Restaurants and Dining | 17.12% |
| 3 | Entertainment | 13.40% |
| 4 | Travel and Transportation | 10.33% |
| 5 | Clothing and Accessories | 8.11% |
| 6 | Electronics and Appliances | 6.33% |
| 7 | Health and Wellness | 4.93% |
| 8 | Home Improvement | 3.82% |
| 9 | Automotive | 2.97% |
| 10 | Education and Books | 2.31% |

**Adopción tecnológica: ¿qué porcentaje del gasto se paga con contactless en cada país?**
Se usa el **país del comercio**, porque mide dónde se acepta el pago. Va de 65.09% (El Salvador) a 63.25% (Guatemala): entre los 17 países hay menos de 2 puntos de diferencia.

<details>
<summary>Ver los 17 países, de mayor a menor</summary>

| País | % contactless |
|---|---|
| El Salvador | 65.09% |
| Nicaragua | 64.49% |
| Costa Rica | 64.44% |
| Honduras | 64.28% |
| Ecuador | 64.16% |
| Chile | 64.02% |
| Panama | 63.98% |
| Paraguay | 63.78% |
| Uruguay | 63.77% |
| Republica Dominicana | 63.69% |
| Argentina | 63.61% |
| Mexico | 63.57% |
| Peru | 63.52% |
| Brazil | 63.51% |
| Bolivia | 63.48% |
| Colombia | 63.48% |
| Guatemala | 63.25% |

</details>

Las cifras de control de cada indicador están en `data/kpis/`.

## Herramientas

| Herramienta | Para qué la usé |
|---|---|
| **DuckDB** (desde DBeaver) | Revisar, limpiar y calcular los indicadores en SQL. Lee el CSV y los Excel directamente, sin modificar los originales. Es gratuito y corre en local. |
| **Tableau Prep** | Apoyo visual para revisar los datos y comprobar rápido el resultado de la limpieza. |
| **Tableau** | Dashboard principal, publicado en Tableau Public. |
| **Power BI** | Dashboard complementario con los mismos indicadores, en formato PBIP (archivos de texto que se pueden revisar y versionar). |

## Cómo lo hice

```
data/raw ──► vista clean (SQL) ──► data/clean/clean.csv ──► Tableau y Power BI
                    │
                    └──► 02_kpis.sql y 03_cashback.sql ──► data/kpis (cifras de control)
```

### 1. Revisar la calidad de los datos

Antes de limpiar, revisé los datos de tres formas:

1. **Ver la tabla completa** con `SELECT * FROM raw_transac;` (vista sobre el CSV original, definida al inicio de `00_perfilado.sql`), para conocer las columnas y detectar a simple vista formatos o valores raros.
2. **Consultas típicas para confirmar o descartar cada problema:** variantes de escritura, formatos de fecha y hora, montos negativos, en cero o nulos, categorías que no están en el maestro, filas duplicadas y si el JOIN con el maestro duplica filas. Están en [`sql/00_perfilado.sql`](sql/00_perfilado.sql), una consulta por tema.
3. **Tableau Prep:** su perfil por columna muestra de un vistazo los valores distintos y las distribuciones. Con él confirmo más rápido los hallazgos y que la limpieza quedó bien.

### 2. Limpiar en una sola vista

Toda la limpieza está en la vista `clean` ([`sql/01_limpieza.sql`](sql/01_limpieza.sql)). Así todos los indicadores parten de la misma base y cada regla se escribe una sola vez.

| Tema | Qué encontré | Qué decidí |
|---|---|---|
| Montos negativos | 2,400 registros (≈0.1%) con monto negativo, sin una compra "espejo" asociada. No hay montos en cero. | Los excluyo por considerarlos inválidos (posible error de signo). Es un supuesto: no pude verificar su origen. |
| Categoría `mcg_id = 35` | 12,000 registros con una categoría que no existe en el maestro `mcg_list`. | La conservo como **"Sin categoria"** con `LEFT JOIN`, para no perder gasto. Validé que el JOIN no duplica filas (mismo conteo antes y después). |
| Fechas | Dos formatos: `dd/mm/aaaa` y `dd-mm-aaaa`. | Las convierto a tipo fecha probando ambos formatos (`try_strptime` + `COALESCE`). |
| Horas | Algunas con punto (`hh.mm`). | Reemplazo el punto por dos puntos y convierto a tipo hora. |
| Países | Variantes con tildes y "Brasil"/"Brazil". | Unifico sin tildes y uso "Brazil". |
| Tipo de producto | Variantes (credit, crédito, debit, débito…). | Unifico en **Credito** y **Debito**. "Prepago" figura en el diccionario, pero no aparece en los datos. |
| `is_xb` (compra internacional) | No es consistente con las columnas de país. | Para "exterior" comparo el país de la tarjeta con el país del comercio. |
| Periodo | Datos de enero a junio 2024. | Trimestres analizados: Q1 y Q2. |
| Duplicados | No hay filas duplicadas exactas. | Sin acción. |

### 3. Calcular los indicadores y el cashback

`sql/02_kpis.sql` calcula los cinco indicadores y `sql/03_cashback.sql` la campaña, siempre desde `clean`. Reglas de la campaña:

- **Base:** compras de tarjetas de crédito emitidas en Chile en comercios fuera de Chile (campo `ctry_mrch`), del 1 al 31 de mayo de 2024. No uso `is_xb` porque no coincide con las columnas de país.
- **Premio:** 7% de esa base.
- **Tope:** 50 USD por tarjeta, aplicado **después de sumar** todas sus compras del mes, no a cada transacción. Es lo que baja el costo de 512,906.23 a 178,608.19 USD.

### 4. Construir los dashboards

- Leen `data/clean/clean.csv` y calculan los indicadores desde los datos limpios, no desde resultados ya agregados, para que los filtros funcionen.
- Comparé sus cifras con los CSV de `data/kpis/`.
- Usan los colores de la marca: azul `#1A56DB`, amarillo `#FBBF24` y morado `#7C3AED`.
- Cada sección empieza con una frase que resume el hallazgo principal. Esas frases y todas las cifras se calculan con los datos, no están escritas a mano.

## Cómo usar el dashboard de Tableau (principal)

- **Filtros** (barra superior): Trimestre, Mes, Producto, Tipo de tarjeta, País y Categoría. Están conectados entre sí: cada uno muestra solo los valores que siguen disponibles.
- **Clic en un mes** de las líneas de "Pulso del Mes": cambia el mes seleccionado.
- **Clic en un país del mapa**: muestra a la derecha el desglose de ese país por categoría. Otro clic lo oculta y vuelve el ranking de países.
- **Pasar el mouse** sobre un gráfico: muestra una lectura del dato y, en categorías y países, un mini gráfico del gasto por mes.
- **Qué responde a Mes y Trimestre:**
  - KPI 3, 4 y 5 y el Pulso del Mes responden a ambos.
  - KPI 1 y 2 responden solo a Trimestre, porque el requerimiento los define por trimestre.
  - La **Campaña Cashback** no responde a ninguno: la pregunta está fijada en mayo 2024.

## Dashboard de Power BI

Versión complementaria. Calcula los mismos indicadores desde `clean.csv` con medidas DAX y da las mismas cifras que Tableau.

**Enlace:** https://app.powerbi.com/groups/me/reports/4563c5e1-9c11-412c-b006-f392a2e6addf?ctid=48ba00e0-002e-4cb0-b501-07385d34ec34&pbi_source=linkShare (pide iniciar sesión; si no abre, revisar el PDF `dashboard/powerbi/masterplop_powerbi.pdf`).

- **Barra de filtros:** Trimestre, Mes, Tipo de Tarjeta, Producto, País del Comercio y Categoría (desplegables de selección múltiple).
- **Tarjetas ejecutivas:** Gasto Total, Tarjetas Activas, Ticket Promedio y % Gasto Contactless; cambian con los filtros.
- **Clic en una barra** (categoría, país o producto): filtra los demás gráficos.
- **Ícono ?** de cada tarjeta y gráfico: explica qué muestra y cómo se calcula. Al pasar el mouse aparece una lectura del dato.
- Mes y Trimestre funcionan igual que en Tableau.
- Las únicas cifras fijas son las reglas de la campaña: 7%, tope de 50 USD, Chile y mayo 2024.

## Estructura del proyecto

```
masterplop-analytic-engineer/
├── data/
│   ├── raw/      # Archivos originales, sin modificar
│   ├── clean/    # clean.csv: datos limpios que leen los dashboards
│   └── kpis/     # Resultados de cada indicador calculados en SQL (cifras de control)
├── sql/
│   ├── 00_perfilado.sql        # Consultas para revisar la calidad de los datos
│   ├── 01_limpieza.sql         # Vista "clean": datos estandarizados
│   ├── 02_kpis.sql             # Indicadores 1 a 5
│   ├── 03_cashback.sql         # Costo de la campaña de cashback
│   └── 04_exportar_clean.sql   # Exporta la vista "clean" a data/clean/clean.csv
├── dashboard/
│   ├── tableau/masterplop.twbx # Dashboard de Tableau (incluye los datos)
│   └── powerbi/
│       ├── pbip/                     # Dashboard de Power BI en formato PBIP
│       └── masterplop_powerbi.pdf    # Vista del dashboard de Power BI en PDF
├── docs/ailog.md               # Registro de uso de IA
└── README.md
```

> **Archivos grandes:** `data/raw/db_transac.csv` (207 MB) y `data/clean/clean.csv` (258 MB) superan el límite de 100 MB por archivo de GitHub. Si no están en el repositorio, se colocan a mano (el original) o se regeneran con los pasos siguientes (el limpio).

## Cómo reproducirlo

1. Colocar los archivos originales en `data/raw/`: `db_transac.csv`, `mcg_list.xlsx` y `Diccionario.xlsx`.
2. Abrir una conexión DuckDB en memoria (en DBeaver u otro cliente).
3. Si se ejecuta en otro equipo, ajustar las rutas de los archivos en `01_limpieza.sql` (líneas `FROM` / `LEFT JOIN`) y en `04_exportar_clean.sql`, y crear antes la carpeta `data/clean/`.
4. Ejecutar en orden:
   1. `01_limpieza.sql`: crea la macro `norm_pais` y la vista `clean`.
   2. `02_kpis.sql` y `03_cashback.sql`: los resultados coinciden con los CSV de `data/kpis/`.
   3. `04_exportar_clean.sql`: genera `data/clean/clean.csv`.

   `00_perfilado.sql` es opcional: son las consultas con las que revisé la calidad de los datos.

### Abrir los dashboards

- **Tableau:** abrir `dashboard/tableau/masterplop.twbx` con Tableau Desktop o Tableau Public. El archivo ya incluye un extracto con los datos, así que no necesita `clean.csv`.
- **Power BI:**
  1. Abrir `dashboard/powerbi/pbip/masterplop.pbip`.
  2. Si la ruta de la carpeta cambió, ir a **Inicio → Transformar datos → Editar parámetros → RutaClean** e indicar la carpeta de `data\clean\`, terminada en `\`.
  3. Pulsar **Actualizar** para cargar los datos.
  4. Las medidas DAX están agrupadas por KPI en carpetas.

## Notas sobre la publicación en Tableau Public

El libro funcionaba en Tableau Desktop pero daba un error interno al cargar en Tableau Public. Lo aislé publicando versiones de prueba y probando cada hoja y cada dashboard en el servidor por separado. Encontré dos causas:

1. **Nombres de hoja con el símbolo "%".** Tableau Public no cargaba esas hojas. Las renombré; no se ven en el dashboard.
2. **Los clics en el gráfico Q1 vs Q2 que cambiaban el Trimestre.** Con esas acciones el dashboard no cargaba. Las quité; el trimestre se cambia con su filtro.

## Cómo funcionaría en producción

En este desafío los dashboards leen un CSV exportado, es decir, una "foto" de los datos. En un entorno real:

- Los datos crudos llegarían a un data warehouse (por ejemplo, BigQuery), con carga incremental por fecha para no reprocesar todo el historial.
- La limpieza sería una vista o tabla que se actualiza con consultas programadas.
- Las transformaciones estarían versionadas en Git (por ejemplo, con dbt), en capas: datos crudos, `clean` y tablas con los indicadores ya calculados.
- Tableau y Power BI se conectarían directamente al warehouse, con actualización programada.
- Agregaría pruebas automáticas: conteos antes y después del JOIN, valores nulos, montos negativos y categorías sin maestro, con una alerta cuando alguna falle (por ejemplo, si aparece un tipo de producto que queda como `REVISAR`).
- Daría permisos por rol o país, para que cada gerencia vea solo sus datos.

## Uso de IA

Usé IA como apoyo durante el desafío. El detalle está en [`docs/ailog.md`](docs/ailog.md).
