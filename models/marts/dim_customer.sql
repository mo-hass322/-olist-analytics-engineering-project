WITH customers AS (

    SELECT *
    FROM {{ ref('int_customers') }}

),

geolocation AS (

    SELECT
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng

    FROM {{ ref('int_geolocation') }}

)

SELECT

    -- Surrogate key
    ROW_NUMBER() OVER (
        ORDER BY c.customer_id
    ) AS customer_key,

    -- All original customer columns
    c.customer_id,
    c.customer_unique_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,

    -- Geographic enrichment
    g.geolocation_lat,
    g.geolocation_lng

FROM customers c

LEFT JOIN geolocation g
    ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix