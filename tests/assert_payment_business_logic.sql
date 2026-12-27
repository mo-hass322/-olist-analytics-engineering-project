SELECT *
FROM {{ ref('payment_fact') }}
WHERE payment_value < 0
   OR payment_value IS NULL
   OR payment_installments < 0
   OR payment_sequential < 1