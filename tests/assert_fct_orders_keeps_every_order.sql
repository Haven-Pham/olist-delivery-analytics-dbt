select s.n as source_orders, f.n as fact_orders
from (select count(*) as n from {{ ref('stg_orders') }}) as s
cross join (select count(*) as n from {{ ref('fct_orders') }}) as f
where s.n <> f.n
