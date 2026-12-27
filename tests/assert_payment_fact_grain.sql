SELECT
    order_key,
    payment_sequential,
    COUNT(*) AS row_count
FROM {{ ref('payment_fact') }}
GROUP BY
    order_key,
    payment_sequential
HAVING COUNT(*) > 1