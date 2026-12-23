{% snapshot snap_rna__loan %}

{{
    config(
        unique_key='account_id',
        strategy='timestamp',
        updated_at='updated_at',
        hard_deletes='invalidate'
    )
}}

select
    {{ dbt_utils.star(
        from=ref('stg_rna__loan'),
        except=['is_source_deleted', 'is_fivetran_deleted', 'fivetran_synced_at']
    ) }}

from {{ ref('stg_rna__loan') }}

{% endsnapshot %}
