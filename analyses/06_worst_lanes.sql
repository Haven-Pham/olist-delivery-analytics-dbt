-- Lanes large enough to read, ranked by the late orders they would remove if they matched the network's late rate.
with network as (
    select sum(late_orders) * 1.0 / sum(delivered_orders) as late_rate from {{ ref('mart_lane_performance') }}
)

select
    l.seller_state || ' to ' || l.customer_state as lane,
    l.delivered_orders,
    l.late_orders,
    l.late_pct,
    l.average_days_to_deliver,
    l.average_days_promised,
    l.average_review,
    l.late_orders - l.delivered_orders * n.late_rate as excess_late_orders
from {{ ref('mart_lane_performance') }} as l
cross join network as n
where l.delivered_orders >= 200
order by excess_late_orders desc
limit 15
