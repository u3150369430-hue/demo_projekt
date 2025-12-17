{% macro format_currency(column_name, currency='CZK') %}
    concat(
        round({{ column_name }}, 2)::varchar, 
        ' {{ currency }}'
    )
{% endmacro %}


