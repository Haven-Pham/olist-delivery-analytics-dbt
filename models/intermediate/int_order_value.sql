-- One row per order. The seller of the most valuable item stands for the order when one seller is needed.
select
    order_id,
    count(*) as items,
    count(distinct seller_id) as sellers,
    sum(price) as goods_value,
    sum(freight_value) as freight_value,
    max(shipping_limit_at) as shipping_limit_at,
    arg_max(seller_id, price + freight_value) as primary_seller_id
from {{ ref('stg_order_items') }}
group by 1
