{#- Half-open interval check: effective_from is inclusive, effective_to exclusive.
    Compares in UTC because staging stores timestamps as timestamp_ntz. -#}
{% macro is_effective(from_column='effective_from', to_column='effective_to') -%}
    {{ from_column }} <= convert_timezone('UTC', current_timestamp())::timestamp_ntz
    and (
        {{ to_column }} is null
        or {{ to_column }} > convert_timezone('UTC', current_timestamp())::timestamp_ntz
    )
{%- endmacro %}
