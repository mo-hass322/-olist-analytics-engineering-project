WITH refrance AS(SELECT 
       o.order_key,
       r.latest_review_id,
       o.customer_key,        
       r.avg_review,
       r.latest_review_score,
       r.scored_reviews_count,
       r.total_review_count,
       r.latest_review_answer_at        
FROM {{ ref('int_order_review') }} AS r
LEFT JOIN {{ ref('dim_orders') }} AS o
  ON r.order_id = o.order_id   
)

SELECT 
    order_key,
    latest_review_id,
    customer_key,    
    avg_review,  
    latest_review_score, 
    scored_reviews_count,
    total_review_count,
    latest_review_answer_at 
FROM refrance