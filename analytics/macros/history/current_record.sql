{% macro current_record(relation_alias=none, valid_to_column='dbt_valid_to') -%}
    {% if relation_alias %}{{ relation_alias }}.{% endif %}{{ valid_to_column }} is null
{%- endmacro %}
