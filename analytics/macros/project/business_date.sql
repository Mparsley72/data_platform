{#- The bank's current business date, or the as_of_date var when a run is pinned.
    Models use this instead of current_date so replays and unit tests are deterministic. -#}
{% macro business_date() -%}
    {%- if var('as_of_date', none) -%}
        '{{ var("as_of_date") }}'::date
    {%- else -%}
        convert_timezone('{{ var("business_timezone") }}', current_timestamp())::date
    {%- endif -%}
{%- endmacro %}
