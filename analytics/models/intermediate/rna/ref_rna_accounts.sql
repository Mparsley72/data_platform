with accounts as (

    select
        account_id,
        product_id,
        branch_id,
        account_status,
        currency_code,
        open_date,
        close_date,
        created_at,
        updated_at

    from {{ ref('stg_rna__account') }}

    where not is_deleted

),

products as (

    select
        product_id,
        product_code,
        product_name,
        product_family,
        product_type

    from {{ ref('stg_rna__product') }}

)

select
    accounts.account_id,
    accounts.product_id,
    products.product_code,
    products.product_name,
    products.product_family,
    products.product_type,
    accounts.branch_id,
    accounts.account_status,
    accounts.close_date is null as is_open,
    accounts.currency_code,
    accounts.open_date,
    accounts.close_date,
    accounts.created_at,
    accounts.updated_at

from accounts
left join products
    on accounts.product_id = products.product_id
