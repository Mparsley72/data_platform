{#- Tags every column that declares `config.meta.pii` in its properties file.
    The tag carries the masking policies and propagates to downstream objects,
    so classification lives beside the column definition rather than in Terraform. -#}
{% macro apply_pii_tags() -%}
    {%- if execute and var('pii_tagging_enabled', true) -%}
        {%- set clauses = [] -%}
        {%- for column in model.columns.values() -%}
            {%- set classification = column.get('config', {}).get('meta', {}).get('pii') -%}
            {%- if classification -%}
                {%- do clauses.append(
                    'column ' ~ column.name ~ ' set tag ' ~ var('pii_tag') ~ " = '" ~ classification ~ "'"
                ) -%}
            {%- endif -%}
        {%- endfor -%}
        {%- if clauses -%}
            alter {{ 'view' if model.config.materialized == 'view' else 'table' }} {{ this }}
            modify {{ clauses | join(', ') }}
        {%- endif -%}
    {%- endif -%}
{%- endmacro %}
