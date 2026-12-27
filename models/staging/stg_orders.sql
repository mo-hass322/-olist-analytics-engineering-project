WITH source AS(SELECT order_id,     
       customer_id,
       order_status,
       TRY_CAST(NULLIF(CAST(order_purchase_timestamp AS VARCHAR),'')AS DATE) AS order_purchase_date,
       TRY_CAST(NULLIF(CAST(order_approved_at AS VARCHAR),'')AS DATE) AS order_approved_date,
       TRY_CAST(NULLIF(CAST(order_delivered_carrier_date  AS VARCHAR),'')AS DATE) AS order_delivered_carrier_date,
       TRY_CAST(NULLIF(CAST(order_delivered_customer_date AS VARCHAR),'')AS DATE) AS order_delivered_customer_date,    
       TRY_CAST(NULLIF(CAST(order_estimated_delivery_date  AS VARCHAR),'')AS DATE) AS order_estimated_delivery_date
FROM {{ source('olist_raw','olist_orders_dataset') }}),

cleaned AS(
SELECT 
    order_id,
    customer_id,
    order_status,
    order_purchase_date,
    order_approved_date,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM source 
) 

SELECT * 
FROM cleaned