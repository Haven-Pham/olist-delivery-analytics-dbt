select
    cast(date_trunc('month', purchased_at) as date) as month,
    count(*) as delivered_orders,
    avg(is_late::int) * 100 as late_pct,
    avg(days_to_deliver) as average_days_to_deliver,
    avg(days_promised) as average_days_promised,
    avg(days_promised) - avg(days_to_deliver) as average_days_early,
    avg(review_score) as average_review
from {{ ref('fct_orders') }}
where is_delivered and in_analysis_window
group by 1
order by 1
