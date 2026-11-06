{% test dbt_utils_unique_pair(model, first, second) %}
select {{ first }}, {{ second }} from {{ model }} group by 1, 2 having count(*) > 1
{% endtest %}
