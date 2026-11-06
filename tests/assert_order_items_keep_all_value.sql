-- The item fact must carry exactly the value in the source: a failed join would lose or duplicate money.
with source_total as (select sum(price + freight_value) as value from {{ ref('stg_order_items') }}),
     fact_total as (select sum(price + freight_value) as value from {{ ref('fct_order_items') }})
select s.value as source_value, f.value as fact_value
from source_total as s cross join fact_total as f
where abs(s.value - f.value) > 0.01
