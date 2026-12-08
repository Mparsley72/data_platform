with salesforce_accounts as (

    select
        account_id,
        account_name,
        account_type

    from {{ ref('stg_salesforce__account') }}

    where not is_deleted

),

active_approved_account_mapping as (

    select
        source_record_id as salesforce_account_id,
        rna_customer_id,
        party_id,
        match_method

    from {{ ref('map_party_source_identity') }}

    where source_system = 'SALESFORCE'
      and source_record_type = 'ACCOUNT'
      and rna_customer_id is not null
      and current_timestamp() >= effective_from
      and (effective_to is null or current_timestamp() < effective_to)

),

rna_customers as (

    select
        customer_id,
        customer_type,
        customer_status

    from {{ ref('dim_customer') }}

)

select
    salesforce_accounts.account_id as salesforce_account_id,
    mapping.rna_customer_id,
    mapping.party_id,
    salesforce_accounts.account_name,
    salesforce_accounts.account_type as salesforce_account_type,
    rna_customers.customer_type as rna_customer_type,
    rna_customers.customer_status as rna_customer_status,
    mapping.match_method as identity_match_method

from salesforce_accounts
inner join active_approved_account_mapping as mapping
    on salesforce_accounts.account_id = mapping.salesforce_account_id
inner join rna_customers
    on mapping.rna_customer_id = rna_customers.customer_id
