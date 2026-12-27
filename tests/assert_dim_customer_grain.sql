SELECT
    customer_key,
    COUNT(*) AS row_count
FROM {{ ref('dim_customer') }}
GROUP BY customer_key
HAVING COUNT(*) > 1