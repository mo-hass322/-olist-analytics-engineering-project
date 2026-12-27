SELECT *
FROM {{ ref('int_order_review') }}
WHERE (avg_review IS NOT NULL
       AND (avg_review < 1 OR avg_review > 5))

   OR (latest_review_score IS NOT NULL
       AND (latest_review_score < 1 OR latest_review_score > 5))

   OR scored_reviews_count < 0
   OR total_review_count < 0
   OR scored_reviews_count > total_review_count