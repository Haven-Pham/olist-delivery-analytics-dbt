select
    s.seller_id,
    s.zip_prefix,
    s.city,
    s.state,
    r.region,
    z.latitude,
    z.longitude
from {{ ref('stg_sellers') }} as s
left join {{ ref('state_regions') }} as r using (state)
left join {{ ref('stg_zip_locations') }} as z using (zip_prefix)
