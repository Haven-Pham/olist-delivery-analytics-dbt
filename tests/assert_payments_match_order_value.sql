{{ config(severity='warn', warn_if='> 400') }}
-- The source has a known small mismatch between payments and items on about 300 orders. Warn if it grows.
select order_id, payment_value, goods_value + freight_value as order_value
from {{ ref('fct_orders') }}
where abs(payment_value - (goods_value + freight_value)) > 0.05
