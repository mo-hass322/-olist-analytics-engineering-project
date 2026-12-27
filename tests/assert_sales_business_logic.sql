SELECT
    order_key,
    order_item_id,
    price,
    freight_value,
    total_item_order_value
FROM {{ ref('sales_fact') }}
WHERE ABS(
    total_item_order_value - (price + freight_value)
) > 0.01