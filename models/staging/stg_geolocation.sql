WITH source AS (
    SELECT geolocation_zip_code_prefix,
           geolocation_lat,
           geolocation_lng,
           CASE
               WHEN geolocation_city IN ('são paulo', 'sa£o paulo', 'sp') THEN 'sao paulo'   -- 'sa£o' = broken encoding
               WHEN geolocation_city = 'chuí'                     THEN 'chui'
               WHEN geolocation_city = 'santa vitória do palmar'  THEN 'santa vitoria do palmar'
               WHEN geolocation_city = 'jaguarão'                 THEN 'jaguarao'
               WHEN geolocation_city = '...arraial do cabo'       THEN 'arraial do cabo'
               WHEN geolocation_city = 'aceguá'                   THEN 'acegua'
               WHEN geolocation_city = 'pedro osório'             THEN 'pedro osorio'
               WHEN geolocation_city = 'camaquã'                  THEN 'camaqua'
               WHEN geolocation_city = 'são lourenço do sul'      THEN 'sao lourenco do sul'
               ELSE geolocation_city
           END AS geolocation_city,
           geolocation_state,
           ROW_NUMBER() OVER (
               PARTITION BY geolocation_zip_code_prefix, geolocation_lat, geolocation_lng
               ORDER BY geolocation_state
           ) AS rn
    FROM {{ source('olist_raw','olist_geolocation_dataset') }}
),
cleaned AS(
SELECT geolocation_zip_code_prefix,
       geolocation_lat,
       geolocation_lng,
       {{ clean_text('geolocation_city') }} AS geolocation_city,
       geolocation_state
FROM source
WHERE rn = 1)

SELECT * 
FROM cleaned
