select
    coalesce(late_cause, 'Not late') as cause,
    count(*) as delivered_orders,
    sum(goods_value + freight_value) as order_value,
    count(*) * 100.0 / sum(count(*)) over () as share_of_delivered_pct,
    count(*) filter (where is_late) * 100.0 / nullif(sum(count(*) filter (where is_late)) over (), 0) as share_of_late_pct,
    avg(days_past_promise) as average_days_past_promise,
    avg(review_score) as average_review
from {{ ref('fct_orders') }}
where is_delivered and in_analysis_window
group by 1
order by 2 desc
