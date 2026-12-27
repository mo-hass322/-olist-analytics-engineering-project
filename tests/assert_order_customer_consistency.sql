SELECT
    o.order_id,
    o.customer_id,

    c.customer_id AS matched_customer_id,
    c.customer_key,
    c.customer_unique_id

FROM {{ ref('dim_orders') }} o

LEFT JOIN {{ ref('dim_customer') }} c
    ON o.customer_id = c.customer_id

WHERE
    c.customer_id IS NULL
    OR o.customer_key IS DISTINCT FROM c.customer_key
    OR o.customer_unique_id IS DISTINCT FROM c.customer_unique_id