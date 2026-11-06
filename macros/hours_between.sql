{% macro days_between(start_at, end_at) %}
    (date_diff('minute', {{ start_at }}, {{ end_at }}) / 1440.0)
{% endmacro %}
