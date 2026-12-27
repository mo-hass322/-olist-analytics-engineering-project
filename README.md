# Olist E-Commerce Analytics Warehouse

A dimensional warehouse for the Brazilian Olist marketplace, built with **dbt Core** and **DuckDB** and served to **Power BI**. It turns eight operational tables with different grains into a tested model for sales, payments, reviews and delivery analysis.

## The problem

Marketplace data is split across orders, items, payments, reviews, customers, sellers, products and postcodes. Joining them naively repeats payment and review values once per item, and confuses a customer record with a person. The warehouse answers four business questions without those errors:

- What sells, where, and through which sellers?
- How do buyers pay?
- Are delivery promises kept?
- How does delivery relate to review scores?

## Highlights

| Area | What is implemented |
|---|---|
| Layered dbt project | Staging → intermediate → marts, plus monitoring models |
| Dimensional model | 6 dimensions and 4 facts, one fact per business process |
| Grain protection | Payments, items, reviews and delivery are never joined fact to fact |
| Identity modeling | Customer record (`customer_id`) kept distinct from person (`customer_unique_id`) |
| Testing | 135 data tests and 1 unit test, including 5 custom SQL assertions |
| Monitoring | Source anomalies reported without blocking the build |
| BI layer | Power BI project (PBIP) with six report pages and two drill-through pages |

## Architecture

```mermaid
flowchart LR
  CSV["Raw Olist tables<br/>8 sources"] --> STG["Staging<br/>type, clean, de-duplicate"]
  SEED["Seed<br/>category translation"] --> INT
  STG --> INT["Intermediate<br/>conform and aggregate"]
  STG --> MART
  INT --> MART["Marts<br/>6 dimensions, 4 facts"]
  MART --> MON["Monitoring<br/>2 anomaly models"]
  MART --> PBI["Power BI<br/>semantic model and report"]
```

| Layer | Responsibility |
|---|---|
| Staging (8 models) | One model per source: type casting, text cleaning, exact de-duplication |
| Intermediate (5) | Order and customer conformance, category translation, ZIP and review aggregation |
| Marts (10) | Surrogate keys, dimensions and facts |
| Monitoring (2) | Lists anomalous rows for investigation |

Full dependency graph: [Pipeline architecture](docs/architecture.md) · [SVG](docs/assets/pipeline_dag.svg)

## Data model

```mermaid
erDiagram
  dim_customer ||--o{ dim_orders : "customer_key"
  dim_customer ||--o{ sales_fact : "customer_key"
  dim_customer ||--o{ review_fact : "customer_key"
  dim_date ||--o{ dim_orders : "5 date roles"
  dim_orders ||--o{ sales_fact : "order_key"
  dim_orders ||--o{ payment_fact : "order_key"
  dim_orders ||--o| review_fact : "order_key"
  dim_orders ||--|| order_delivery_fact : "order_key"
  dim_sellers ||--o{ sales_fact : "seller_key"
  dim_products ||--o{ sales_fact : "product_key"
  dim_payment_type ||--o{ payment_fact : "payment_type_key"
```

| Table | Grain (one row per) |
|---|---|
| `sales_fact` | Order item |
| `payment_fact` | Payment record: order + `payment_sequential` |
| `review_fact` | Reviewed order |
| `order_delivery_fact` | Order, in any status |
| `dim_orders` | Order |
| `dim_customer` | Customer record (`customer_id`) |
| `dim_sellers` / `dim_products` | Seller / product |
| `dim_payment_type` | Payment method |
| `dim_date` | Calendar day, 2016 to 2020 |

`dim_date` plays five roles: purchase, approval, carrier handover, customer delivery and estimated delivery.

Columns, keys and relationships: [Dimensional model](docs/data_model.md) · [Detailed diagram](docs/assets/dimensional_model.svg)

## Data quality

The project separates rules that **must hold** from source behaviour that **should be watched**.

| | Build-blocking tests | Monitoring models |
|---|---|---|
| Purpose | Protect model integrity | Surface anomalies |
| On violation | `dbt build` fails and skips downstream models | Rows appear in a table; build continues |
| Examples | Unique grain keys, foreign keys, date keys | Zero installments; delivery before carrier handover |

| Test type | Count | Examples |
|---|---|---|
| `not_null` | 80 | Keys, prices, payment values |
| `unique` | 23 | `order_key`, `sales_key`, ZIP prefix in `int_geolocation` |
| `relationships` | 19 | Facts to dimensions, date keys to `dim_date` (2 ZIP checks only warn) |
| `accepted_values` | 8 | Order status, payment type, review score |
| Custom SQL | 5 | Customer preservation, order-customer match, date keys, payment grain |
| Unit | 1 | Review aggregation and latest-review selection |

## Engineering decisions

**A person is not a customer record.** `customer_unique_id` can own several `customer_id` values, and 39 people in this dataset appear in more than one state. `dim_customer` therefore keeps one row per `customer_id`, and orders join on it, so each order keeps its own location. Person-level metrics count `customer_unique_id`.

**ZIP prefixes need aggregating.** Geolocation has many points per prefix. Exact duplicate points are removed, coordinates are averaged per prefix, and customers and sellers are `LEFT JOIN`ed so unmatched ones are kept.

**Payments stay at their own grain.** An order can have several payment records. Joining them to items would multiply both, so they live in `payment_fact` with `dim_payment_type`. Payment value is not allocated to products or sellers.

**Reviews are reduced to one row per order.** The model keeps the average score, review counts and the latest review, ranked by creation date, then answer time, then ID.

**Missing dates stay missing.** Durations and `is_late` / `is_early` are NULL when an input date is absent. Only `is_delivery_completed` is always true or false.

**Not every anomaly should stop a pipeline.** Source quirks that the model cannot correct are monitored instead of failing the build.

## Technology

| Tool | Role |
|---|---|
| dbt Core | Transformations, lineage, tests, documentation |
| DuckDB | Local analytical database |
| dbt_utils | Hashed `sales_key` |
| Power BI (PBIP, DAX, Power Query) | Semantic model and report, connected through ODBC |

## Dashboard

| Page | Questions | Example KPIs |
|---|---|---|
| Executive Overview | How is the marketplace doing? | Total Sales, Total Orders, On-Time Delivery Rate |
| Sales & Products | What drives revenue? | Average Order Value, Freight to Price Ratio |
| Customer Analytics | Who buys, and do they return? | Repeat Customer Rate, RFM segments |
| Seller Performance | Who sells and serves well? | Dispatch Compliance, Seller Performance Index |
| Payments & Reviews | How do buyers pay and rate? | Installment Share, Review Gap |
| Delivery & Logistics | Are promises kept? | Late Delivery Rate, Average Days Late |

Sales means item price, excluding freight and canceled or unavailable orders.

> Status: the report definition and model pass schema and parser checks. It has not yet been validated by a refresh in Power BI Desktop, so no screenshots or result values are published.

<!-- Add screenshots to docs/assets/ after verification, then link them here. -->

## Project structure

```text
.
├── README.md
├── dbt_project.yml
├── packages.yml
├── macros/                 # clean_text
├── seeds/                  # product_category_name_translation
├── models/
│   ├── sources.yml
│   ├── stg_layer/
│   ├── int_layer/
│   ├── mart_layer/
│   └── monitoring/
├── tests/                  # custom SQL assertions
├── powerbi/                # OlistDashboard.pbip, report and semantic model
└── docs/
    ├── architecture.md
    ├── data_model.md
    └── assets/
```

## Run it

**Prerequisites:** Python, Git, and the Olist CSV files ("Brazilian E-Commerce Public Dataset by Olist" on Kaggle).

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install dbt-duckdb
```

Add a profile to `~/.dbt/profiles.yml`. Its top-level name must match `profile:` in `dbt_project.yml`.

```yaml
olist:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: dev.duckdb
```

Load the eight CSVs into the `raw` schema, naming each table after its file. One way, with the files in `data/`:

```python
import duckdb, pathlib
con = duckdb.connect("dev.duckdb")
con.execute("CREATE SCHEMA IF NOT EXISTS raw")
for f in pathlib.Path("data").glob("olist_*_dataset.csv"):
    con.execute(f"CREATE OR REPLACE TABLE raw.{f.stem} AS SELECT * FROM read_csv_auto('{f.as_posix()}')")
con.close()
```

Then build and test:

```bash
dbt deps                 # install packages
dbt build                # seed, run and test in dependency order
dbt test                 # rerun tests only
dbt docs generate
dbt docs serve
```

For Power BI, install the 64-bit DuckDB ODBC driver, open `powerbi/OlistDashboard.pbip`, set the `DatabasePath` and `MartSchema` parameters, and refresh.

## Known limitations

- **Review de-duplication:** staging partitions on `review_id` alone, so a review shared by several orders is kept for only one of them.
- **Day-level delivery times:** order timestamps are cast to dates in staging.
- **Geography:** coordinates are ZIP-prefix averages.
- **Surrogate keys:** `ROW_NUMBER()` keys can change between rebuilds; rebuild dimensions and facts together.
- **Catalog:** the data has no product or seller names.
