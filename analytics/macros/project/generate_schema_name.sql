{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {%- set layer_schema = target.schema -%}
    {%- else -%}
        {%- set layer_schema = custom_schema_name | trim -%}
    {%- endif -%}
    {%- set invocation_context = env_var('DBT_CLOUD_INVOCATION_CONTEXT', '') -%}
    {%- if invocation_context == 'ci' -%}
        {%- if not modules.re.match('^dbt_cloud_pr_', target.schema | lower) -%}
            {{ exceptions.raise_compiler_error(
                "dbt Cloud CI must use its dbt_cloud_pr_ schema to isolate pull request builds."
            ) }}
        {%- endif -%}
        {{ target.schema }}
    {%- elif target.name == 'dev' -%}
        {%- set developer_name = env_var('DBT_DEVELOPER_NAME', '') | trim -%}
        {%- if not developer_name -%}
            {{ exceptions.raise_compiler_error(
                "DBT_DEVELOPER_NAME must be set for the dev target so developer schemas do not collide."
            ) }}
        {%- endif -%}
        {%- if not modules.re.match('^[A-Za-z][A-Za-z0-9_]*$', developer_name) -%}
            {{ exceptions.raise_compiler_error(
                "DBT_DEVELOPER_NAME must start with a letter and contain only letters, numbers, and underscores."
            ) }}
        {%- endif -%}
        {{ developer_name | upper }}_{{ layer_schema | upper }}
    {%- else -%}
        {{ layer_schema }}
    {%- endif -%}
{%- endmacro %}
