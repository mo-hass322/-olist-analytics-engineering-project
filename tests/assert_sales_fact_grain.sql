SELECT
    order_key,
    order_item_id,
    COUNT(*) AS row_count
FROM {{ ref('sales_fact') }}
GROUP BY
    order_key,
    order_item_id
HAVING COUNT(*) > 1