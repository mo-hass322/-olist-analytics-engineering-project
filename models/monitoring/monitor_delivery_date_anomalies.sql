SELECT
    order_id,
    order_status,
    order_delivered_carrier_date,
    order_delivered_customer_date,

    CASE
        WHEN order_delivered_customer_date
             < order_delivered_carrier_date
        THEN 'Customer delivered before carrier'

    END AS issue_type

FROM {{ ref('dim_orders') }}

WHERE order_delivered_customer_date
      < order_delivered_carrier_date