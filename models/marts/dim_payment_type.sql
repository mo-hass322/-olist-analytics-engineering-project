WITH refrance AS (
SELECT 
    DISTINCT payment_type
FROM {{ ref('stg_order_payments') }}
),
cte AS (
SELECT ROW_NUMBER() OVER (ORDER BY payment_type) AS payment_type_key,
       payment_type
FROM refrance)

SELECT 
   payment_type_key,
   payment_type 
FROM cte