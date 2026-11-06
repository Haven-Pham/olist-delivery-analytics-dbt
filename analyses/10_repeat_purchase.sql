-- Do people come back after a late first order? Only first orders with at least 180 days of possible follow-up count.
with sequenced as (
    select
        person_id,
        purchased_at,
        is_late,
        review_score,
        row_number() over (partition by person_id order by purchased_at, order_id) as purchase_number,
        lead(purchased_at) over (partition by person_id order by purchased_at, order_id) as next_purchase_at
    from {{ ref('fct_orders') }}
    where is_delivered and in_analysis_window
),

first_orders as (
    select *, next_purchase_at is not null and next_purchase_at <= purchased_at + interval 180 day as came_back
    from sequenced
    where purchase_number = 1
      and purchased_at <= date '{{ var("analysis_end") }}' - interval 180 day
)

select
    is_late as first_order_late,
    count(*) as people,
    sum(came_back::int) as came_back_within_180_days,
    avg(came_back::int) * 100 as repeat_pct
from first_orders
group by 1
order by 1
