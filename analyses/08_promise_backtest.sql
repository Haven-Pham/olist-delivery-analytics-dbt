-- Could promises be shorter? Rules come only from earlier months, and they are tested on later ones.
with long_form as (
    select purchase_month, days_taken, current_promise_days as promise, 'Current promise' as rule, review_score from {{ ref('mart_promise_backtest') }}
    union all select purchase_month, days_taken, promise_days_p95, '95th percentile of the lane', review_score from {{ ref('mart_promise_backtest') }}
    union all select purchase_month, days_taken, promise_days_p90, '90th percentile of the lane', review_score from {{ ref('mart_promise_backtest') }}
    union all select purchase_month, days_taken, promise_days_p80, '80th percentile of the lane', review_score from {{ ref('mart_promise_backtest') }}
)

select
    rule,
    count(*) as orders,
    avg(promise) as average_promise_days,
    median(promise) as median_promise_days,
    avg((days_taken > promise)::int) * 100 as late_pct,
    avg(promise - days_taken) as average_days_early
from long_form
where purchase_month >= date '{{ var("backtest_start") }}'
group by 1
order by 3 desc
