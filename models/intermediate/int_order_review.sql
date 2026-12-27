WITH stg_reviews AS (
SELECT *
FROM {{ ref('stg_order_review') }}
),

order_review_metrics AS(
SELECT 
    order_id,
    ROUND(AVG(review_score),2) AS avg_review,
    COUNT(review_score) AS scored_reviews_count,
    COUNT(*) AS total_review_count,
    MAX(review_answer_timestamp) AS latest_review_answer_at
FROM stg_reviews
GROUP BY order_id
), 

latest_review_per_order AS (
SELECT 
    order_id,
    review_id AS latest_review_id,
    review_score AS latest_review_score,
    ROW_NUMBER() OVER(PARTITION BY order_id ORDER BY review_answer_timestamp DESC NULLS LAST,
         review_creation_date DESC NULLS LAST) AS rn
FROM stg_reviews    
)

SELECT 
    m.order_id,
    l.latest_review_id,
    m.avg_review,
    l.latest_review_score,
    m.scored_reviews_count,
    m.total_review_count,
    m.latest_review_answer_at    
FROM order_review_metrics AS m
LEFT JOIN latest_review_per_order AS l
     ON m.order_id = l.order_id AND l.rn = 1 