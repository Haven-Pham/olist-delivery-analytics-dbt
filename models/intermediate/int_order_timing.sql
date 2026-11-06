-- Delivery stages and the cause of lateness for each order.
with base as (
    select
        o.*,
        v.items,
        v.sellers,
        v.goods_value,
        v.freight_value,
        v.shipping_limit_at,
        v.primary_seller_id,
        o.order_status = 'delivered' and o.delivered_at is not null as is_delivered
    from {{ ref('stg_orders') }} as o
    left join {{ ref('int_order_value') }} as v using (order_id)
),

timed as (
    select
        *,
        -- Some timestamps are out of order in the source. Stage durations are unreliable for these orders.
        (handed_to_carrier_at < purchased_at or handed_to_carrier_at > delivered_at or approved_at > handed_to_carrier_at) as has_timestamp_anomaly,
        {{ days_between('purchased_at', 'delivered_at') }} as days_to_deliver,
        {{ days_between('purchased_at', 'handed_to_carrier_at') }} as days_to_handoff,
        {{ days_between('handed_to_carrier_at', 'delivered_at') }} as days_with_carrier,
        {{ days_between('purchased_at', 'cast(promised_date as timestamp)') }} as days_promised,
        date_diff('day', promised_date, cast(delivered_at as date)) as days_past_promise,
        greatest(date_diff('minute', shipping_limit_at, handed_to_carrier_at), 0) as seller_overrun_minutes
    from base
),

flagged as (
    select
        *,
        is_delivered and days_past_promise > 0 as is_late,
        is_delivered and seller_overrun_minutes > 0 as seller_missed_limit
    from timed
)

select
    *,
    case
        when not is_late then null
        when handed_to_carrier_at is null or shipping_limit_at is null then 'Unknown'
        when seller_overrun_minutes = 0 then 'Seller on time, carrier or promise'
        -- Would the order have arrived on time if the seller had handed over at the limit?
        when cast(delivered_at - to_minutes(seller_overrun_minutes) as date) <= promised_date then 'Seller delay alone'
        else 'Seller delay and carrier or promise'
    end as late_cause
from flagged
