with open_deposit_accounts as (

    select
        account_id,
        open_date

    from {{ ref('ref_rna_accounts') }}

    where product_family = 'DEPOSIT'
        and is_open

),

customer_activity as (

    select
        account_id,
        max(effective_date) as last_customer_activity_date

    from {{ ref('tr_account_transaction_classify') }}

    where is_customer_initiated
        and not is_reversed
        and effective_date <= {{ business_date() }}
    group by account_id

)

select
    open_deposit_accounts.account_id,
    customer_activity.last_customer_activity_date,
    -- An account that was never used counts as inactive from its open date.
    datediff(
        day,
        coalesce(customer_activity.last_customer_activity_date, open_deposit_accounts.open_date),
        {{ business_date() }}
    ) as days_inactive,
    days_inactive >= {{ var('dormancy_threshold_days') }} as is_dormant

from open_deposit_accounts
left join customer_activity
    on open_deposit_accounts.account_id = customer_activity.account_id
