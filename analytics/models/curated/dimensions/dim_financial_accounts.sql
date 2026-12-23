with accounts as (

    select *

    from {{ ref('ref_rna_accounts') }}

),

primary_owners as (

    select
        account_id,
        rna_customer_id

    from {{ ref('map_account_customers') }}

    where is_primary_owner

)

select
    accounts.account_id,
    primary_owners.rna_customer_id as primary_customer_id,
    accounts.branch_id,
    accounts.product_code,
    accounts.product_name,
    accounts.product_family,
    accounts.product_type,
    accounts.account_status,
    accounts.is_open,
    accounts.currency_code,
    accounts.open_date,
    accounts.close_date

from accounts
left join primary_owners
    on accounts.account_id = primary_owners.account_id
