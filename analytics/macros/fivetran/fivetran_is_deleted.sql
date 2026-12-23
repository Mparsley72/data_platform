{% macro fivetran_is_deleted(column_name='_fivetran_deleted') -%}
    coalesce({{ column_name }}::boolean, false)
{%- endmacro %}
