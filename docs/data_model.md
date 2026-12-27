# Dimensional model

[Back to README](../README.md)

```mermaid
erDiagram
  dim_customer ||--o{ dim_orders : "customer_key"
  dim_customer ||--o{ sales_fact : "customer_key"
  dim_customer ||--o{ review_fact : "customer_key"
  dim_date ||--o{ dim_orders : "purchase_date_key"
  dim_date |o--o{ dim_orders : "approved_date_key"
  dim_date |o--o{ dim_orders : "delivered_carrier_date_key"
  dim_date |o--o{ dim_orders : "delivered_customer_date_key"
  dim_date |o--o{ dim_orders : "estimated_delivery_date_key"
  dim_orders ||--o{ sales_fact : "order_key"
  dim_orders ||--o{ payment_fact : "order_key"
  dim_orders ||--o| review_fact : "order_key"
  dim_orders ||--|| order_delivery_fact : "order_key"
  dim_sellers ||--o{ sales_fact : "seller_key"
  dim_products ||--o{ sales_fact : "product_key"
  dim_payment_type ||--o{ payment_fact : "payment_type_key"
  dim_customer {
    int customer_key PK
    string customer_id "business key"
    string customer_unique_id "business key"
    int customer_zip_code_prefix
    string customer_city
    string customer_state
    decimal geolocation_lat
    decimal geolocation_lng
  }
  dim_orders {
    int order_key PK
    int customer_key FK
    string order_id "business key"
    string customer_id "business key"
    string customer_unique_id "business key"
    string order_status
    date order_purchase_date
    date order_approved_date
    date order_delivered_carrier_date
    date order_delivered_customer_date
    date order_estimated_delivery_date
    int purchase_date_key FK
    int approved_date_key FK
    int delivered_carrier_date_key FK
    int delivered_customer_date_key FK
    int estimated_delivery_date_key FK
  }
  dim_products {
    int product_key PK
    string product_id "business key"
    string product_category_name
    string product_category_name_english
    int product_name_lenght
    int product_description_lenght
    int product_photos_qty
    decimal product_weight_g
    decimal product_length_cm
    decimal product_height_cm
    decimal product_width_cm
  }
  dim_sellers {
    int seller_key PK
    string seller_id "business key"
    int seller_zip_code_prefix
    string seller_city
    string seller_state
    decimal geolocation_lat
    decimal geolocation_lng
  }
  dim_date {
    int date_key PK
    date full_date
    int year
    int quarter
    int month
    string month_name
    int day
    string day_name
    int day_of_week
    int day_of_year
    int week_of_year
    boolean is_weekend
    boolean is_weekday
    string quarter_name
    string year_month
    string date_string
    date first_day_of_month
    date last_day_of_month
  }
  dim_payment_type {
    int payment_type_key PK
    string payment_type
  }
  sales_fact {
    string sales_key PK
    int order_key FK
    int customer_key FK
    int order_item_id
    int seller_key FK
    int product_key FK
    date shipping_limit_date
    decimal price
    decimal freight_value
    decimal total_item_order_value
  }
  payment_fact {
    int order_key PK, FK
    int payment_type_key FK
    int payment_sequential PK
    int payment_installments
    decimal payment_value
  }
  review_fact {
    int order_key PK, FK
    string latest_review_id
    int customer_key FK
    decimal avg_review
    int latest_review_score
    int scored_reviews_count
    int total_review_count
    timestamp latest_review_answer_at
  }
  order_delivery_fact {
    int order_key PK, FK
    decimal preparation_days
    decimal shipping_days
    decimal total_delivery_days
    decimal expected_delivery_days
    decimal delivery_delay_days
    boolean is_late
    boolean is_early
    boolean is_delivery_completed
  }
```

[Open as SVG](assets/dimensional_model.svg)

Key markers show logical keys enforced by dbt tests, not database constraints. Types are logical; columns passed through from raw tables depend on how those were loaded.

## Keys

| Table | Primary key | Business key | Generation |
|---|---|---|---|
| `dim_customer` | `customer_key` | `customer_id` | `ROW_NUMBER` by `customer_id` |
| `dim_orders` | `order_key` | `order_id` | `ROW_NUMBER` by `order_id` |
| `dim_sellers` | `seller_key` | `seller_id` | `ROW_NUMBER` by `seller_id` |
| `dim_products` | `product_key` | `product_id` | `ROW_NUMBER` by `product_id` |
| `dim_payment_type` | `payment_type_key` | `payment_type` | `ROW_NUMBER` by name |
| `dim_date` | `date_key` | `full_date` | `YYYYMMDD` integer |
| `sales_fact` | `sales_key` | `order_id` + `order_item_id` (`order_id` via `dim_orders`) | Hash |
| `payment_fact` | `order_key`, `payment_sequential` | | |
| `review_fact`, `order_delivery_fact` | `order_key` | | |

`customer_key`: surrogate key generated in the data warehouse to uniquely identify each customer record in `dim_customer`. It links orders and related fact records to that record. Unlike `customer_unique_id`, it identifies one `customer_id` record, not the person.

## Relationships

| Parent | Child | Cardinality | Key |
|---|---|---|---|
| `dim_customer` | `dim_orders`, `sales_fact`, `review_fact` | 1 : many | `customer_key` |
| `dim_orders` | `sales_fact`, `payment_fact` | 1 : 0..many | `order_key` |
| `dim_orders` | `review_fact` | 1 : 0..1 | `order_key` |
| `dim_orders` | `order_delivery_fact` | 1 : 1 | `order_key` |
| `dim_sellers`, `dim_products` | `sales_fact` | 1 : many | `seller_key`, `product_key` |
| `dim_payment_type` | `payment_fact` | 1 : many | `payment_type_key` |
| `dim_date` | `dim_orders` | 1 : many, five roles | `*_date_key` |

`dim_customer` allows many orders per record, although Olist normally issues a new `customer_id` for each order.

## Facts

| Fact | Process | Measures | Note |
|---|---|---|---|
| `sales_fact` | Selling items | price, freight, item total | Only fact with product and seller keys |
| `payment_fact` | Paying | value, installments | No customer, product or seller keys |
| `review_fact` | Rating | average and latest score, counts | Reviewed orders only |
| `order_delivery_fact` | Fulfilling | preparation, shipping, total, expected and delay days; flags | Every order; NULL where dates are missing |

Order attributes (status, lifecycle dates) stay in `dim_orders`; derived durations and flags belong to `order_delivery_fact`.

## Role-playing dates

| Role | Key in `dim_orders` | Nullable |
|---|---|---|
| Purchase | `purchase_date_key` | No |
| Approval | `approved_date_key` | Yes |
| Carrier handover | `delivered_carrier_date_key` | Yes |
| Customer delivery | `delivered_customer_date_key` | Yes |
| Estimated delivery | `estimated_delivery_date_key` | Yes |

`sales_fact.shipping_limit_date` and `review_fact.latest_review_answer_at` are plain dates/timestamps, not keys to `dim_date`.

## Analysing across processes

Facts are combined only after each is aggregated, through shared dimensions. Reviews by delivery delay, for example, go through `dim_orders`. Items and payments of one order are never joined row to row.

## Use in Power BI

The semantic model filters facts along one path: `dim_customer` → `dim_orders` → facts. The warehouse keys `sales_fact.customer_key` and `review_fact.customer_key` are deliberately **not** related there, to avoid a second path. Purchase date is the active date relationship; the other four are inactive. A derived `customer_person` table (one row per `customer_unique_id`, built in Power Query SQL) supports RFM and repeat analysis. It is not a dbt model.
