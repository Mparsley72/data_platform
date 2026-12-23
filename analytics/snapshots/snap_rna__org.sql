{% snapshot snap_rna__org %}

{{
    config(
        unique_key='org_id',
        strategy='check',
        check_cols=[
            'legal_name',
            'doing_business_as_name',
            'org_type',
            'email_address',
            'phone_number',
            'status',
            'updated_at',
            'is_deleted'
        ],
        hard_deletes='invalidate'
    )
}}

select
    {{ dbt_utils.star(
        from=ref('stg_rna__org'),
        except=['is_source_deleted', 'is_fivetran_deleted', 'fivetran_synced_at']
    ) }}

from {{ ref('stg_rna__org') }}

{% endsnapshot %}
