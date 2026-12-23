{% snapshot snap_rna__person %}

{{
    config(
        unique_key='person_id',
        strategy='check',
        check_cols=[
            'first_name',
            'middle_name',
            'last_name',
            'preferred_name',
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
        from=ref('stg_rna__person'),
        except=['is_source_deleted', 'is_fivetran_deleted', 'fivetran_synced_at']
    ) }}

from {{ ref('stg_rna__person') }}

{% endsnapshot %}
