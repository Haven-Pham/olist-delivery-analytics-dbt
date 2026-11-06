-- A few categories have no English translation, and some products have no category at all.
select
    p.product_id,
    coalesce(t.product_category_name_english, p.product_category_name, 'unknown') as category,
    p.product_weight_g as weight_g,
    p.product_length_cm as length_cm,
    p.product_height_cm as height_cm,
    p.product_width_cm as width_cm
from {{ source('olist', 'products') }} as p
left join {{ source('olist', 'category_translation') }} as t using (product_category_name)
