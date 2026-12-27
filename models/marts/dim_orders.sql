WITH orders AS (

    SELECT *
    FROM {{ ref('int_orders') }}

),

customers AS (

    SELECT
        customer_id,
        customer_key,
        customer_unique_id

    FROM {{ ref('dim_customer') }}

)

SELECT

    -- Surrogate key
    ROW_NUMBER() OVER (
        ORDER BY o.order_id
    ) AS order_key,

    -- Natural key
    o.order_id,

    -- Customer information
    o.customer_id,
    c.customer_key,
    c.customer_unique_id,

    -- Order status
    o.order_status,

    -- Order dates
    o.order_purchase_date,
    o.order_approved_date,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date, 
    -- Date keys
CAST(STRFTIME(o.order_purchase_date, '%Y%m%d') AS INTEGER)
    AS purchase_date_key,

CAST(STRFTIME(o.order_approved_date, '%Y%m%d') AS INTEGER)
    AS approved_date_key,

CAST(STRFTIME(o.order_delivered_carrier_date, '%Y%m%d') AS INTEGER)
    AS delivered_carrier_date_key,

CAST(STRFTIME(o.order_delivered_customer_date, '%Y%m%d') AS INTEGER)
    AS delivered_customer_date_key,

CAST(STRFTIME(o.order_estimated_delivery_date, '%Y%m%d') AS INTEGER)
    AS estimated_delivery_date_key

FROM orders AS o

LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id