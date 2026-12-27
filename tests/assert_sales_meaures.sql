SELECT *
FROM {{ ref('sales_fact') }}
WHERE price < 0
   OR freight_value < 0
   OR price IS NULL
   OR freight_value IS NULL