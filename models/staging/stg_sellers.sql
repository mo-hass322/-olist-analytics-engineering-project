WITH source AS(
SELECT 
       seller_id,
       seller_zip_code_prefix,
       CASE WHEN {{ clean_text('seller_city') }} ~ '^[0-9]+$' THEN NULL 
       ELSE {{ clean_text('seller_city') }}  END AS seller_city,
       seller_state
FROM {{ source('olist_raw','olist_sellers_dataset') }}),

cleaned AS(
SELECT 
  seller_id,seller_zip_code_prefix,seller_city,seller_state
FROM source 
) 
SELECT * 
FROM cleaned