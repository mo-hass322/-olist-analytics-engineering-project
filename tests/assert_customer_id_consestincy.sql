SELECT
    customer_id
FROM {{ ref('stg_customers') }}
GROUP BY customer_id
HAVING
    COUNT(DISTINCT customer_unique_id) > 1
    OR COUNT(DISTINCT customer_state) > 1
    OR COUNT(DISTINCT customer_zip_code_prefix) > 1