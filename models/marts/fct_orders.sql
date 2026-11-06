-- One row per order: the main table for delivery analysis.
with payments as (
    select order_id, sum(payment_value) as payment_value
    from {{ ref('stg_order_payments') }}
    group by 1
)

select
    t.order_id,
    t.customer_id,
    c.person_id,
    t.primary_seller_id,
    t.order_status,
    t.purchased_at,
    t.approved_at,
    t.handed_to_carrier_at,
    t.delivered_at,
    t.promised_date,
    t.shipping_limit_at,
    cast(t.purchased_at as date) between date '{{ var("analysis_start") }}' and date '{{ var("analysis_end") }}' as in_analysis_window,
    t.items,
    t.sellers,
    t.goods_value,
    t.freight_value,
    p.payment_value,
    c.state as customer_state,
    c.region as customer_region,
    s.state as seller_state,
    s.region as seller_region,
    c.state = s.state as is_same_state,
    {{ haversine_km('s.latitude', 's.longitude', 'c.latitude', 'c.longitude') }} as distance_km,
    t.is_delivered,
    t.is_late,
    t.seller_missed_limit,
    t.has_timestamp_anomaly,
    t.days_to_deliver,
    t.days_to_handoff,
    t.days_with_carrier,
    t.days_promised,
    t.days_past_promise,
    t.seller_overrun_minutes,
    t.late_cause,
    r.review_score,
    r.reviews_on_order
from {{ ref('int_order_timing') }} as t
left join {{ ref('dim_customers') }} as c using (customer_id)
left join {{ ref('dim_sellers') }} as s on t.primary_seller_id = s.seller_id
left join {{ ref('stg_order_reviews') }} as r using (order_id)
left join payments as p using (order_id)
