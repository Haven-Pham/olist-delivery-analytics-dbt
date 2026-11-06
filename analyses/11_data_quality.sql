select 'Orders in source' as checked, count(*)::double as value from {{ ref('stg_orders') }}
union all select 'Orders in analysis window, delivered', count(*) from {{ ref('fct_orders') }} where is_delivered and in_analysis_window
union all select 'Orders with no items', count(*) from {{ ref('fct_orders') }} where items is null
union all select 'Delivered orders with out-of-order timestamps', count(*) from {{ ref('fct_orders') }} where is_delivered and has_timestamp_anomaly
union all select 'Delivered orders with no delivery date', count(*) from {{ ref('stg_orders') }} where order_status = 'delivered' and delivered_at is null
union all select 'Orders with more than one review', count(*) from {{ ref('fct_orders') }} where reviews_on_order > 1
union all select 'Orders where payments and value differ by over 0.05', count(*) from {{ ref('fct_orders') }} where abs(payment_value - (goods_value + freight_value)) > 0.05
union all select 'Orders with several sellers', count(*) from {{ ref('fct_orders') }} where sellers > 1
union all select 'Orders with no distance, zip not located', count(*) from {{ ref('fct_orders') }} where distance_km is null and items is not null
union all select 'Products with unknown category', count(*) from {{ ref('dim_products') }} where category = 'unknown'
union all select 'Delivered orders with no review', count(*) from {{ ref('fct_orders') }} where is_delivered and review_score is null
union all select 'People with more than one order', count(*) from (select person_id from {{ ref('fct_orders') }} group by 1 having count(*) > 1)
