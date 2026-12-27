
WITH source AS (
    SELECT
        review_id,
        order_id,
        review_score,

        CASE
            WHEN {{ clean_text('review_comment_title') }} = ''
                THEN 'Unknown'
            ELSE review_comment_title
        END AS review_comment_title,

        CASE
            WHEN {{ clean_text('review_comment_message') }} = ''
                THEN 'Unknown'
            ELSE review_comment_message
        END AS review_comment_message,

        TRY_CAST(
    NULLIF(
        TRIM(CAST(review_creation_date AS VARCHAR)),
        '0000-00-00'
    ) AS DATE
) AS review_creation_date,

TRY_CAST(
    NULLIF(
        TRIM(CAST(review_answer_timestamp AS VARCHAR)),
        '0000-00-00 00:00:00'
    ) AS TIMESTAMP
) AS review_answer_timestamp,
        ROW_NUMBER() OVER (
    PARTITION BY review_id,order_id
    ORDER BY review_answer_timestamp , review_creation_date DESC NULLS LAST
) AS rn

    FROM {{ source('olist_raw', 'olist_order_reviews_dataset') }}
),

cleaned AS (
    SELECT
        review_id,
        order_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp
    FROM source
    WHERE rn = 1
)

SELECT *
FROM cleaned
