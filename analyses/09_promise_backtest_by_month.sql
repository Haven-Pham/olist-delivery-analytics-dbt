select
    purchase_month,
    count(*) as orders,
    avg(current_promise_days) as current_promise_days,
    avg(promise_days_p90) as rule_promise_days,
    avg((days_taken > current_promise_days)::int) * 100 as current_late_pct,
    avg((days_taken > promise_days_p90)::int) * 100 as rule_late_pct,
    avg(days_taken) as actual_days,
    avg((rule_source = 'Lane')::int) * 100 as lane_rule_share_pct
from {{ ref('mart_promise_backtest') }}
group by 1
order by 1
