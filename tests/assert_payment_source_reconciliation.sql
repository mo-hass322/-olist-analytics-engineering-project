WITH source_count AS (
    SELECT COUNT(*) AS total
    FROM {{ ref('stg_order_payments') }}
),

mart_count AS (
    SELECT COUNT(*) AS total
    FROM {{ ref('payment_fact') }}
)

SELECT
    source_count.total AS source_count,
    mart_count.total AS mart_count
FROM source_count
CROSS JOIN mart_count
WHERE source_count.total != mart_count.total