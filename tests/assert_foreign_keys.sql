WITH sales_fk_errors AS (

    SELECT
        'sales_fact' AS source_table,
        'customer_key' AS foreign_key,
        f.customer_key AS invalid_key
    FROM {{ ref('sales_fact') }} f
    LEFT JOIN {{ ref('dim_customer') }} d
        ON f.customer_key = d.customer_key
    WHERE f.customer_key IS NOT NULL
      AND d.customer_key IS NULL

    UNION ALL

    SELECT
        'sales_fact',
        'order_key',
        f.order_key
    FROM {{ ref('sales_fact') }} f
    LEFT JOIN {{ ref('dim_orders') }} d
        ON f.order_key = d.order_key
    WHERE f.order_key IS NOT NULL
      AND d.order_key IS NULL

),

payment_fk_errors AS (

    SELECT
        'payment_fact',
        'order_key',
        f.order_key
    FROM {{ ref('payment_fact') }} f
    LEFT JOIN {{ ref('dim_orders') }} d
        ON f.order_key = d.order_key
    WHERE f.order_key IS NOT NULL
      AND d.order_key IS NULL

    UNION ALL

    SELECT
        'payment_fact',
        'payment_type_key',
        f.payment_type_key
    FROM {{ ref('payment_fact') }} f
    LEFT JOIN {{ ref('dim_payment_type') }} d
        ON f.payment_type_key = d.payment_type_key
    WHERE f.payment_type_key IS NOT NULL
      AND d.payment_type_key IS NULL

)

SELECT * FROM sales_fk_errors

UNION ALL

SELECT * FROM payment_fk_errors