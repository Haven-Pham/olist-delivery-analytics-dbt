-- How strongly does arriving past the promise, and by how much, go with the review?
with bucketed as (
    select
        case
            when days_past_promise <= -14 then '1. 14+ days early'
            when days_past_promise <= -7 then '2. 7-13 days early'
            when days_past_promise <= 0 then '3. 0-6 days early'
            when days_past_promise <= 3 then '4. 1-3 days late'
            when days_past_promise <= 7 then '5. 4-7 days late'
            else '6. 8+ days late'
        end as arrival,
        review_score
    from {{ ref('fct_orders') }}
    where is_delivered and in_analysis_window and review_score is not null
)

select
    arrival,
    count(*) as reviewed_orders,
    avg(review_score) as average_review,
    avg((review_score <= 2)::int) * 100 as low_review_pct,
    avg((review_score = 5)::int) * 100 as five_star_pct
from bucketed
group by 1
order by 1
