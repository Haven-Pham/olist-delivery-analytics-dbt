select
    cast(d as date) as date_day,
    extract(year from d) as year,
    extract(month from d) as month,
    cast(date_trunc('month', d) as date) as month_start,
    dayname(d) as weekday,
    cast(d as date) between date '{{ var("analysis_start") }}' and date '{{ var("analysis_end") }}' as in_analysis_window
from generate_series(date '2016-09-01', date '2018-12-31', interval 1 day) as t(d)
