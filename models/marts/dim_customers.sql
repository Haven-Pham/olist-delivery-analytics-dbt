select
    c.customer_id,
    c.person_id,
    c.zip_prefix,
    c.city,
    c.state,
    r.region,
    z.latitude,
    z.longitude
from {{ ref('stg_customers') }} as c
left join {{ ref('state_regions') }} as r using (state)
left join {{ ref('stg_zip_locations') }} as z using (zip_prefix)
