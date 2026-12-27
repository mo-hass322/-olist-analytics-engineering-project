WITH source AS (
    SELECT order_id,
           order_item_id,
           product_id,
           seller_id,
           DATE(shipping_limit_date) AS shipping_limit_date,
           price,
           freight_value,
           ROW_NUMBER() OVER (
               PARTITION BY order_id, order_item_id, product_id, seller_id
               ORDER BY shipping_limit_date
           ) AS rn
    FROM {{ source('olist_raw','olist_order_items_dataset') }}
),
cleaned AS(
SELECT order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value
FROM source
WHERE rn = 1)

SELECT * 
FROM cleaned 