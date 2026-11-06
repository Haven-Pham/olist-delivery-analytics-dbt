-- Delivered orders in the analysis window, by seller state and customer state.
select
    seller_state,
    customer_state,
    seller_region,
    customer_region,
    count(*) as delivered_orders,
    sum(is_late::int) as late_orders,
    avg(is_late::int) * 100 as late_pct,
    avg(days_to_deliver) as average_days_to_deliver,
    avg(days_promised) as average_days_promised,
    avg(days_promised - days_to_deliver) as average_days_early,
    avg(distance_km) as average_distance_km,
    avg(freight_value / nullif(goods_value, 0)) * 100 as freight_as_pct_of_goods,
    avg(review_score) as average_review
from {{ ref('fct_orders') }}
where is_delivered and in_analysis_window and seller_state is not null
group by 1, 2, 3, 4
