select order_id
from {{ ref('fct_orders') }}
where is_late and late_cause is null
