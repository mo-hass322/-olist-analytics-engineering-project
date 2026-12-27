WITH source AS (

    SELECT
        customer_id,
        customer_unique_id,
        customer_zip_code_prefix,
        customer_city,
        customer_state

    FROM {{ ref('stg_customers') }}

),

deduplicated AS (

    SELECT DISTINCT
        customer_id,
        customer_unique_id,
        customer_zip_code_prefix,
        customer_city,
        customer_state

    FROM source

)

SELECT *
FROM deduplicated