{#- Post-hook for incremental models. A merge never removes rows, so records that
    were soft-deleted upstream after being loaded have to be deleted explicitly. -#}
{% macro delete_source_deleted_rows(source_relation, unique_key, deleted_column='is_deleted') -%}
    {% if is_incremental() %}
        delete from {{ this }}
        where {{ unique_key }} in (
            select {{ unique_key }}
            from {{ source_relation }}
            where {{ deleted_column }}
        )
    {% endif %}
{%- endmacro %}
