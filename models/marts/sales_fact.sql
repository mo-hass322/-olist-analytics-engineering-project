WITH referance AS(SELECT
       {{ dbt_utils.generate_surrogate_key
       (['ori.order_id', 'ori.order_item_id']) }} AS sales_key,    
       ord.order_key,
       ord.customer_key,
       ori.order_item_id,
       se.seller_key,
       pr.product_key,
       ori.shipping_limit_date,
       ori.price,
       ori.freight_value,
       ROUND(ori.price + ori.freight_value, 2) AS total_item_order_value
FROM {{ ref('stg_order_items') }} AS ori
LEFT JOIN {{ ref('dim_orders') }} AS ord ON ori.order_id   = ord.order_id
LEFT JOIN {{ ref('dim_sellers') }}  AS se  ON ori.seller_id  = se.seller_id
LEFT JOIN {{ ref('dim_products') }} AS pr  ON ori.product_id = pr.product_id)

SELECT
    sales_key,
    order_key,
    customer_key,
    order_item_id,
    seller_key,
    product_key,
    shipping_limit_date,
    price,
    freight_value,
    total_item_order_value
FROM referance  