WITH source AS(SELECT {{ clean_text('product_id') }} AS product_id,
       CASE WHEN {{ clean_text('product_category_name') }} = '' THEN 'Unknown'
            ELSE {{ clean_text('product_category_name') }} END AS product_category_name, 
       TRY_CAST(product_name_lenght AS SIGNED) AS product_name_lenght,
       TRY_CAST(product_description_lenght AS SIGNED) AS product_description_lenght,
       TRY_CAST(product_photos_qty AS SIGNED) AS product_photos_qty,
       TRY_CAST(product_weight_g AS DECIMAL(10,2)) AS product_weight_g,
       TRY_CAST(product_length_cm AS DECIMAL(10,2)) AS product_length_cm,
       TRY_CAST(product_height_cm AS DECIMAL(10,2)) AS product_height_cm,
       TRY_CAST(product_width_cm AS DECIMAL(10,2)) AS product_width_cm
FROM {{ source('olist_raw','olist_products_dataset') }}  
),

cleaned AS(
SELECT 
    product_id,product_category_name, 
    product_name_lenght,product_description_lenght,
    product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm
FROM source  
)

SELECT * 
FROM cleaned