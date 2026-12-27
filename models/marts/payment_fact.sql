WITH refrance AS (SELECT ord.order_key,
       pym.payment_type_key,
       py.payment_sequential,
       py.payment_installments,
       py.payment_value
FROM {{ ref('stg_order_payments') }} AS py
LEFT JOIN {{ ref('dim_orders') }} AS ord ON py.order_id = ord.order_id
LEFT JOIN {{ ref('dim_payment_type') }} AS pym ON py.payment_type = pym.payment_type)

SELECT 
    order_key,
    payment_type_key,
    payment_sequential,
    payment_installments,
    payment_value
FROM refrance