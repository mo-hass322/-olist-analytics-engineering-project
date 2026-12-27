SELECT
    order_key,
    payment_type_key,
    payment_sequential,
    payment_installments,
    payment_value
FROM {{ ref('payment_fact') }}
WHERE payment_installments = 0