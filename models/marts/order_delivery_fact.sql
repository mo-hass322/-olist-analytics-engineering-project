WITH orders AS (

    SELECT *
    FROM {{ ref('dim_orders') }}

),

delivery_metrics AS (

    SELECT
        order_key,

        -- Preparation Duration
        CASE
            WHEN order_purchase_date IS NOT NULL
             AND order_delivered_carrier_date IS NOT NULL
            THEN DATE_DIFF(
                'second',
                CAST(order_purchase_date AS TIMESTAMP),
                CAST(order_delivered_carrier_date AS TIMESTAMP)
            ) / 86400.0
            ELSE NULL
        END AS preparation_days,

        -- Shipping Duration
        CASE
            WHEN order_delivered_carrier_date IS NOT NULL
             AND order_delivered_customer_date IS NOT NULL
            THEN DATE_DIFF(
                'second',
                CAST(order_delivered_carrier_date AS TIMESTAMP),
                CAST(order_delivered_customer_date AS TIMESTAMP)
            ) / 86400.0
            ELSE NULL
        END AS shipping_days,

        -- Total Delivery Duration
        CASE
            WHEN order_purchase_date IS NOT NULL
             AND order_delivered_customer_date IS NOT NULL
            THEN DATE_DIFF(
                'second',
                CAST(order_purchase_date AS TIMESTAMP),
                CAST(order_delivered_customer_date AS TIMESTAMP)
            ) / 86400.0
            ELSE NULL
        END AS total_delivery_days,

        -- Expected Delivery Duration
        CASE
            WHEN order_purchase_date IS NOT NULL
             AND order_estimated_delivery_date IS NOT NULL
            THEN DATE_DIFF(
                'second',
                CAST(order_purchase_date AS TIMESTAMP),
                CAST(order_estimated_delivery_date AS TIMESTAMP)
            ) / 86400.0
            ELSE NULL
        END AS expected_delivery_days,

        -- Delivery Delay
        CASE
            WHEN order_delivered_customer_date IS NOT NULL
             AND order_estimated_delivery_date IS NOT NULL
            THEN DATE_DIFF(
                'second',
                CAST(order_estimated_delivery_date AS TIMESTAMP),
                CAST(order_delivered_customer_date AS TIMESTAMP)
            ) / 86400.0
            ELSE NULL
        END AS delivery_delay_days

    FROM orders

)

SELECT
    *,

    -- Late Delivery Indicator
    CASE
        WHEN delivery_delay_days > 0 THEN TRUE
        WHEN delivery_delay_days <= 0 THEN FALSE
        ELSE NULL
    END AS is_late,

    -- Early Delivery Indicator
    CASE
        WHEN delivery_delay_days < 0 THEN TRUE
        WHEN delivery_delay_days >= 0 THEN FALSE
        ELSE NULL
    END AS is_early,

    -- Delivery Completion Indicator
    CASE
        WHEN total_delivery_days IS NOT NULL THEN TRUE
        ELSE FALSE
    END AS is_delivery_completed

FROM delivery_metrics
