{{ config(severity='warn', warn_if='> 2000') }}
-- Timestamps out of order are flagged, not removed. Warn if they become common.
select order_id
from {{ ref('fct_orders') }}
where is_delivered and has_timestamp_anomaly
