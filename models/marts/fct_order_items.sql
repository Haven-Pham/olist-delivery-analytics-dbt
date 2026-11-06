-- One row per item, for product and seller analysis.
select
    i.order_id,
    i.item_sequence,
    i.product_id,
    i.seller_id,
    p.category,
    i.price,
    i.freight_value,
    i.shipping_limit_at,
    o.purchased_at,
    o.in_analysis_window,
    o.customer_state,
    o.is_delivered,
    o.is_late,
    o.review_score
from {{ ref('stg_order_items') }} as i
join {{ ref('fct_orders') }} as o using (order_id)
left join {{ ref('dim_products') }} as p using (product_id)
