-- What promise each order in the test months would have received under each rule.
select
    f.order_id,
    cast(date_trunc('month', f.purchased_at) as date) as purchase_month,
    f.customer_state,
    f.seller_state,
    r.rule_source,
    r.history_orders,
    r.latest_history_at,
    date_diff('day', cast(f.purchased_at as date), cast(f.delivered_at as date)) as days_taken,
    date_diff('day', cast(f.purchased_at as date), f.promised_date) as current_promise_days,
    r.promise_days_p80,
    r.promise_days_p90,
    r.promise_days_p95,
    f.review_score
from {{ ref('fct_orders') }} as f
join {{ ref('int_promise_rules') }} as r
    on r.rule_month = cast(date_trunc('month', f.purchased_at) as date)
   and r.customer_state = f.customer_state
   and r.seller_state = f.seller_state
where f.is_delivered and f.in_analysis_window
