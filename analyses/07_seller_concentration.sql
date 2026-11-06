-- How concentrated is lateness among sellers? Only sellers with enough orders are ranked.
with ranked as (
    select
        *,
        row_number() over (order by late_from_seller_alone desc, seller_id) as seller_rank,
        sum(late_from_seller_alone) over (order by late_from_seller_alone desc, seller_id) as cumulative_seller_late,
        sum(late_orders) over (order by late_from_seller_alone desc, seller_id) as cumulative_late
    from {{ ref('mart_seller_scorecard') }}
),

totals as (
    select count(*) as sellers, sum(late_from_seller_alone) as total_seller_late, sum(late_orders) as total_late from {{ ref('mart_seller_scorecard') }}
)

select
    r.seller_rank,
    r.delivered_orders,
    r.late_orders,
    r.late_from_seller_alone,
    r.missed_limit_pct,
    r.late_pct,
    r.median_days_to_handoff,
    r.average_review,
    r.cumulative_seller_late * 100.0 / t.total_seller_late as cumulative_share_of_seller_late_pct,
    r.seller_rank * 100.0 / t.sellers as share_of_sellers_pct
from ranked as r
cross join totals as t
order by r.seller_rank
