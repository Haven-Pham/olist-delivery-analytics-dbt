-- A promise for each lane and month, built only from orders delivered before that month began.
{% set lookback = var('promise_lookback_months') %}
with months as (
    select cast(month_start as date) as rule_month
    from generate_series(date '{{ var("backtest_start") }}', date '{{ var("analysis_end") }}', interval 1 month) as t(month_start)
),

history as (
    select
        f.customer_state,
        f.seller_state,
        f.delivered_at,
        date_diff('day', cast(f.purchased_at as date), cast(f.delivered_at as date)) as days_taken
    from {{ ref('fct_orders') }} as f
    where f.is_delivered and f.seller_state is not null
),

lane as (
    select
        m.rule_month,
        h.seller_state,
        h.customer_state,
        count(*) as history_orders,
        quantile_cont(h.days_taken, 0.80) as p80,
        quantile_cont(h.days_taken, 0.90) as p90,
        quantile_cont(h.days_taken, 0.95) as p95,
        max(h.delivered_at) as latest_history_at
    from months as m
    join history as h
        on h.delivered_at < m.rule_month
       and h.delivered_at >= m.rule_month - interval ({{ lookback }}) month
    group by 1, 2, 3
),

destination as (
    select
        m.rule_month,
        h.customer_state,
        quantile_cont(h.days_taken, 0.80) as p80,
        quantile_cont(h.days_taken, 0.90) as p90,
        quantile_cont(h.days_taken, 0.95) as p95,
        max(h.delivered_at) as latest_history_at
    from months as m
    join history as h
        on h.delivered_at < m.rule_month
       and h.delivered_at >= m.rule_month - interval ({{ lookback }}) month
    group by 1, 2
)

select
    d.rule_month,
    l.seller_state,
    d.customer_state,
    coalesce(l.history_orders, 0) as history_orders,
    case when l.history_orders >= {{ var('promise_min_orders') }} then 'Lane' else 'Destination state' end as rule_source,
    ceil(case when l.history_orders >= {{ var('promise_min_orders') }} then l.p80 else d.p80 end) as promise_days_p80,
    ceil(case when l.history_orders >= {{ var('promise_min_orders') }} then l.p90 else d.p90 end) as promise_days_p90,
    ceil(case when l.history_orders >= {{ var('promise_min_orders') }} then l.p95 else d.p95 end) as promise_days_p95,
    greatest(coalesce(l.latest_history_at, d.latest_history_at), d.latest_history_at) as latest_history_at
from destination as d
left join lane as l using (rule_month, customer_state)
