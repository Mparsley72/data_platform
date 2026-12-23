{{ configure_dynamic_table('30 minutes') }}

select
    account_id,
    account_name,
    parent_account_id,
    account_type,
    industry,
    owner_id,
    created_at,
    updated_at

from {{ ref('stg_salesforce__account') }}
where not is_deleted
