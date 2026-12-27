with refrance AS(SELECT 
       ors.order_id AS order_id,
       cu.customer_unique_id AS customer_unique_id,
       ors.customer_id AS customer_id,
       ors.order_status AS order_status,
       ors.order_purchase_date,
       ors.order_approved_date,
       ors.order_delivered_carrier_date,
       ors.order_delivered_customer_date,
       ors.order_estimated_delivery_date 
FROM {{ ref('stg_orders') }} AS ors
LEFT JOIN {{ ref('stg_customers') }} AS cu
       ON ors.customer_id = cu.customer_id)

SELECT
    order_id,
    customer_unique_id,
    customer_id,
    order_status, 
    order_purchase_date,
    order_approved_date,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM refrance