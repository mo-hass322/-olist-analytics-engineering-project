# Pipeline architecture

[Back to README](../README.md)

## Dependency graph

Edges are the project's `ref()` and `source()` calls, as parsed by dbt. `dim_date` has no parent: it is generated in SQL.

```mermaid
flowchart LR
  subgraph SOURCE["Raw sources (schema raw)"]
    olist_customers_dataset[olist_customers_dataset]:::source
    olist_geolocation_dataset[olist_geolocation_dataset]:::source
    olist_order_items_dataset[olist_order_items_dataset]:::source
    olist_order_payments_dataset[olist_order_payments_dataset]:::source
    olist_order_reviews_dataset[olist_order_reviews_dataset]:::source
    olist_orders_dataset[olist_orders_dataset]:::source
    olist_products_dataset[olist_products_dataset]:::source
    olist_sellers_dataset[olist_sellers_dataset]:::source
  end
  subgraph SEED["Seed"]
    product_category_name_translation[product_category_name_translation]:::seed
  end
  subgraph STAGING["Staging"]
    stg_customers[stg_customers]:::staging
    stg_geolocation[stg_geolocation]:::staging
    stg_order_items[stg_order_items]:::staging
    stg_order_payments[stg_order_payments]:::staging
    stg_order_review[stg_order_review]:::staging
    stg_orders[stg_orders]:::staging
    stg_products[stg_products]:::staging
    stg_sellers[stg_sellers]:::staging
  end
  subgraph INTER["Intermediate"]
    int_customers[int_customers]:::inter
    int_geolocation[int_geolocation]:::inter
    int_order_review[int_order_review]:::inter
    int_orders[int_orders]:::inter
    int_products[int_products]:::inter
  end
  subgraph DIM["Marts: dimensions"]
    dim_customer[dim_customer]:::dim
    dim_date[dim_date]:::dim
    dim_orders[dim_orders]:::dim
    dim_payment_type[dim_payment_type]:::dim
    dim_products[dim_products]:::dim
    dim_sellers[dim_sellers]:::dim
  end
  subgraph FACT["Marts: facts"]
    order_delivery_fact[order_delivery_fact]:::fact
    payment_fact[payment_fact]:::fact
    review_fact[review_fact]:::fact
    sales_fact[sales_fact]:::fact
  end
  subgraph MONITOR["Monitoring"]
    monitor_delivery_date_anomalies[monitor_delivery_date_anomalies]:::monitor
    monitor_zero_payment_installments[monitor_zero_payment_installments]:::monitor
  end
  dim_orders --> monitor_delivery_date_anomalies
  payment_fact --> monitor_zero_payment_installments
  olist_order_payments_dataset --> stg_order_payments
  olist_sellers_dataset --> stg_sellers
  olist_order_reviews_dataset --> stg_order_review
  olist_products_dataset --> stg_products
  olist_customers_dataset --> stg_customers
  olist_order_items_dataset --> stg_order_items
  olist_geolocation_dataset --> stg_geolocation
  olist_orders_dataset --> stg_orders
  stg_sellers --> dim_sellers
  int_geolocation --> dim_sellers
  int_products --> dim_products
  stg_order_payments --> dim_payment_type
  stg_customers --> int_customers
  stg_orders --> int_orders
  stg_customers --> int_orders
  stg_products --> int_products
  product_category_name_translation --> int_products
  stg_geolocation --> int_geolocation
  stg_order_review --> int_order_review
  int_customers --> dim_customer
  int_geolocation --> dim_customer
  int_orders --> dim_orders
  dim_customer --> dim_orders
  dim_orders --> order_delivery_fact
  stg_order_payments --> payment_fact
  dim_orders --> payment_fact
  dim_payment_type --> payment_fact
  int_order_review --> review_fact
  dim_orders --> review_fact
  stg_order_items --> sales_fact
  dim_orders --> sales_fact
  dim_sellers --> sales_fact
  dim_products --> sales_fact
  classDef source fill:#F1F5F9,stroke:#64748B,color:#0F172A
  classDef seed fill:#FEF3C7,stroke:#B45309,color:#0F172A
  classDef staging fill:#DBEAFE,stroke:#1D4ED8,color:#0F172A
  classDef inter fill:#EDE9FE,stroke:#6D28D9,color:#0F172A
  classDef dim fill:#D1FAE5,stroke:#047857,color:#0F172A
  classDef fact fill:#FFE4E6,stroke:#BE123C,color:#0F172A
  classDef monitor fill:#FFFFFF,stroke:#475569,color:#0F172A,stroke-dasharray:4 3
```

[Open as SVG](assets/pipeline_dag.svg)

Two paths worth noting:

- `int_orders` reads `stg_customers` (not `int_customers`) to attach `customer_unique_id`.
- `payment_fact` and `dim_payment_type` read `stg_order_payments` directly; payments need no intermediate step.

## Staging

| Model | Main transformations |
|---|---|
| `stg_customers` | Cleans city text |
| `stg_orders` | Casts five lifecycle timestamps to dates |
| `stg_order_items` | De-duplicates item rows; casts shipping limit to date |
| `stg_order_payments` | Cleans payment type |
| `stg_order_review` | Fills empty comments, parses dates, de-duplicates on `review_id` |
| `stg_products` | Cleans category, casts numeric attributes |
| `stg_sellers` | Cleans city; numeric-only city values become NULL |
| `stg_geolocation` | Removes repeated ZIP/coordinate points; normalizes some city spellings |

## Intermediate

| Model | Grain | Logic |
|---|---|---|
| `int_customers` | `customer_id` | Removes exact duplicate rows only |
| `int_orders` | `order_id` | Adds `customer_unique_id` |
| `int_products` | `product_id` | Adds English category; unmatched become `Unknown` |
| `int_geolocation` | ZIP prefix | Average latitude/longitude; `MAX` of city and state |
| `int_order_review` | `order_id` | Average score, counts, latest review |

## Marts and monitoring

Marts are described in [the data model](data_model.md).

| Monitor | Lists | Source |
|---|---|---|
| `monitor_zero_payment_installments` | Payments with zero installments | `payment_fact` |
| `monitor_delivery_date_anomalies` | Orders delivered to the customer before the carrier date | `dim_orders` |

## Failure behaviour

`dbt build` tests each model before building its children, so a failed error-severity test stops bad rows from reaching the marts. The two ZIP-to-geolocation relationship tests use `warn`, because some prefixes have no coordinates.
