-- A rule for a month may use only deliveries completed before that month started.
select *
from {{ ref('int_promise_rules') }}
where latest_history_at >= rule_month
