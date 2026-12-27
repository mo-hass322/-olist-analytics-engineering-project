with refrance AS(SELECT ROW_NUMBER() OVER (ORDER BY seller_id) AS seller_key,
     s.seller_id,      
     s.seller_zip_code_prefix,
     s.seller_city,
     s.seller_state,      
     g.geolocation_lat,
     g.geolocation_lng      
FROM  {{ ref('stg_sellers') }} AS s 
LEFT JOIN {{ ref('int_geolocation') }} AS g
  ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix) 

SELECT 
    seller_key, 
    seller_id,     
    seller_zip_code_prefix,
    seller_city,
    seller_state,
    geolocation_lat,
    geolocation_lng,     
FROM refrance 