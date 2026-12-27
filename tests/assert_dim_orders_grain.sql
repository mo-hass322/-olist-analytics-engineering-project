SELECT
    order_id,
    COUNT(*) AS row_count
FROM {{ ref('dim_orders') }}
GROUP BY order_id
HAVING COUNT(*) > 1