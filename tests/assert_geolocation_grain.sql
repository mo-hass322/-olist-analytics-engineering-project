SELECT 
    geolocation_zip_code_prefix,
    COUNT(*) AS row_count 
FROM {{ ref('int_geolocation') }}    
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(*) > 1