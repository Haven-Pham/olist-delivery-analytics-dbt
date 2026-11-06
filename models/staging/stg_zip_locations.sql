-- One point per zip prefix. The median resists stray rows, and coordinates outside Brazil's extremes are removed first.
select
    lpad(cast(geolocation_zip_code_prefix as varchar), 5, '0') as zip_prefix,
    median(geolocation_lat) as latitude,
    median(geolocation_lng) as longitude,
    count(*) as source_rows
from {{ source('olist', 'geolocation') }}
where geolocation_lat between -34 and 6
  and geolocation_lng between -74 and -34
group by 1
