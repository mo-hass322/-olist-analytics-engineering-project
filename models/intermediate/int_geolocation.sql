with refrance AS(SELECT 
    geolocation_zip_code_prefix,
    avg(geolocation_lat) AS geolocation_lat,
    avg(geolocation_lng) AS geolocation_lng,
    max(geolocation_city) AS geolocation_city,
    max(geolocation_state) AS geolocation_state
FROM {{ ref('stg_geolocation') }}
GROUP BY geolocation_zip_code_prefix),

cte AS(
SELECT 
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city, 
    geolocation_state   
FROM refrance 
) 
SELECT * 
FROM cte
