with transactions as (

    select
        transaction_id,
        account_id,
        transaction_type_code,
        debit_credit_code,
        amount,
        channel_code,
        effective_date,
        posted_at,
        reversal_of_transaction_id,
        fivetran_synced_at

    from {{ ref('stg_rna__account_transaction') }}

    where not is_deleted

),

type_categories as (

    select
        transaction_type_code,
        transaction_category,
        is_customer_initiated

    from {{ ref('map_transaction_type_category') }}

),

reversals as (

    select
        reversal_of_transaction_id as reversed_transaction_id,
        max(fivetran_synced_at) as reversal_synced_at

    from transactions
    where reversal_of_transaction_id is not null
    group by reversal_of_transaction_id

)

select
    transactions.transaction_id,
    transactions.account_id,
    transactions.transaction_type_code,
    coalesce(type_categories.transaction_category, 'UNCLASSIFIED') as transaction_category,
    transactions.channel_code,
    transactions.amount,
    iff(transactions.debit_credit_code = 'C', transactions.amount, -transactions.amount) as signed_amount,
    coalesce(type_categories.is_customer_initiated, false) as is_customer_initiated,
    transactions.reversal_of_transaction_id is not null as is_reversal,
    reversals.reversed_transaction_id is not null as is_reversed,
    transactions.effective_date,
    transactions.posted_at,
    -- A reversal changes the original row's is_reversed flag without touching the
    -- original in RNA, so incremental consumers need the later of the two syncs.
    greatest(
        transactions.fivetran_synced_at,
        coalesce(reversals.reversal_synced_at, transactions.fivetran_synced_at)
    ) as last_changed_at

from transactions
left join type_categories
    on transactions.transaction_type_code = type_categories.transaction_type_code
left join reversals
    on transactions.transaction_id = reversals.reversed_transaction_id
