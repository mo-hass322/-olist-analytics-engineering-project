WITH source AS(
     SELECT * 
     FROM {{ source('olist_raw','olist_order_payments_dataset') }}
), 
cleaned AS(     
SELECT
    order_id,
    payment_sequential,
    {{ clean_text('payment_type') }} AS payment_type,
    payment_installments,
    payment_value
FROM source)

SELECT * 
FROM cleaned