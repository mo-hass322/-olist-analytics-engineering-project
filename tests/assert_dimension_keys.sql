SELECT 'dim_customer' AS model_name, customer_key AS invalid_key
FROM {{ ref('dim_customer') }}
WHERE customer_key IS NULL

UNION ALL

SELECT 'dim_orders', order_key
FROM {{ ref('dim_orders') }}
WHERE order_key IS NULL

UNION ALL

SELECT 'dim_payment_type', payment_type_key
FROM {{ ref('dim_payment_type') }}
WHERE payment_type_key IS NULL