-- Every review answer, typed. review_id repeats across orders, so it is not a key.
select
    review_id,
    order_id,
    review_score,
    cast(review_answer_timestamp as timestamp) as answered_at
from {{ source('olist', 'order_reviews') }}
