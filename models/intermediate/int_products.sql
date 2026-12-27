WITH source AS(SELECT {{ clean_text('pr.product_id') }} AS product_id,
       CASE WHEN {{ clean_text('pr.product_category_name') }} = '' THEN 'Unknown'
            ELSE {{ clean_text('pr.product_category_name') }} END AS product_category_name,
        CASE
           WHEN pr.product_category_name = 'Unknown'
             OR t.product_category_name_english IS NULL       
           THEN 'Unknown'
           ELSE t.product_category_name_english
       END AS product_category_name_english,     
       TRY_CAST(pr.product_name_lenght AS SIGNED) AS product_name_lenght,
       TRY_CAST(pr.product_description_lenght AS SIGNED) AS product_description_lenght,
       TRY_CAST(pr.product_photos_qty AS SIGNED) AS product_photos_qty,
       TRY_CAST(pr.product_weight_g AS DECIMAL(10,2)) AS product_weight_g,
       TRY_CAST(pr.product_length_cm AS DECIMAL(10,2)) AS product_length_cm,
       TRY_CAST(pr.product_height_cm AS DECIMAL(10,2)) AS product_height_cm,
       TRY_CAST(pr.product_width_cm AS DECIMAL(10,2)) AS product_width_cm
FROM {{ ref('stg_products') }} AS pr
LEFT join {{ ref('product_category_name_translation') }} AS t
     ON pr.product_category_name = t.product_category_name
),

cleaned AS(
SELECT 
    product_id,product_category_name,product_category_name_english,
    product_name_lenght,product_description_lenght,
    product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm
FROM source  
)

SELECT * 
FROM cleaned