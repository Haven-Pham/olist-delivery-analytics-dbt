select
    product_id,
    category,
    weight_g,
    length_cm,
    height_cm,
    width_cm,
    length_cm * height_cm * width_cm / 1000.0 as volume_litres
from {{ ref('stg_products') }}
