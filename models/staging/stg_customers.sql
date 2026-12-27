WITH source AS (
    SELECT * 
    FROM {{ source('olist_raw','olist_customers_dataset') }}
),
cleaned AS (

SELECT 
     customer_id,
     customer_unique_id,
     customer_zip_code_prefix,
     {{ clean_text('customer_city') }} AS customer_city,     
     customer_state
FROM source 
) 
SELECT * 
FROM cleaned  
 
