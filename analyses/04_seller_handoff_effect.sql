-- Missing the shipping limit is a risk factor, not the main source of late orders. Both views are needed.
select
    seller_missed_limit,
    count(*) as delivered_orders,
    sum(is_late::int) as late_orders,
    avg(is_late::int) * 100 as late_pct,
    sum(is_late::int) * 100.0 / sum(sum(is_late::int)) over () as share_of_late_pct,
    avg(review_score) as average_review
from {{ ref('fct_orders') }}
where is_delivered and in_analysis_window
group by 1
order by 1
