{% macro configure_dynamic_table(production_target_lag='1 hour') -%}
    {%- set production_targets = var('dynamic_table_production_targets', ['prod']) -%}
    {%- set refresh_warehouse = env_var('DBT_DYNAMIC_TABLE_WAREHOUSE', 'ANALYTICS_SMALL_WH') -%}
    {%- if target.name in production_targets %}
        {{ config(
            materialized='dynamic_table',
            snowflake_warehouse=refresh_warehouse,
            target_lag=production_target_lag,
            scheduler='ENABLE',
            refresh_mode='AUTO'
        ) }}
    {%- else %}
        {{ config(
            materialized='dynamic_table',
            snowflake_warehouse=refresh_warehouse,
            target_lag=none,
            scheduler='DISABLE',
            refresh_mode='AUTO'
        ) }}
    {%- endif -%}
{%- endmacro %}
