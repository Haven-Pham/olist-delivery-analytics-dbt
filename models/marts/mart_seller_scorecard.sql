-- Delivered orders in the analysis window, by the seller who stands for each order.
select
    primary_seller_id as seller_id,
    any_value(seller_state) as seller_state,
    count(*) as delivered_orders,
    sum(goods_value + freight_value) as order_value,
    sum(is_late::int) as late_orders,
    sum((late_cause = 'Seller delay alone')::int) as late_from_seller_alone,
    sum(seller_missed_limit::int) as missed_shipping_limit,
    avg(is_late::int) * 100 as late_pct,
    avg(seller_missed_limit::int) * 100 as missed_limit_pct,
    median(days_to_handoff) filter (where not coalesce(has_timestamp_anomaly, false)) as median_days_to_handoff,
    avg(review_score) as average_review
from {{ ref('fct_orders') }}
where is_delivered and in_analysis_window
group by 1
