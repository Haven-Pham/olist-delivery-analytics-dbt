-- An order can have several reviews. The customer's latest answer represents the order, so this has one row per order.
with ranked as (
    select
        order_id,
        review_score,
        answered_at,
        count(*) over (partition by order_id) as reviews_on_order,
        row_number() over (partition by order_id order by answered_at desc, review_id) as recency
    from {{ ref('stg_order_review_answers') }}
)

select order_id, review_score, answered_at, reviews_on_order
from ranked
where recency = 1
