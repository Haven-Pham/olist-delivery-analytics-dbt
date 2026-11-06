select
    customer_state,
    any_value(customer_region) as region,
    count(*) as delivered_orders,
    sum(is_late::int) as late_orders,
    avg(is_late::int) * 100 as late_pct,
    avg(days_to_deliver) as average_days_to_deliver,
    avg(days_promised) as average_days_promised,
    avg(review_score) as average_review,
    sum(is_late::int) * 100.0 / sum(sum(is_late::int)) over () as share_of_late_pct,
    count(*) * 100.0 / sum(count(*)) over () as share_of_orders_pct
from {{ ref('fct_orders') }}
where is_delivered and in_analysis_window
group by 1
order by late_orders desc
