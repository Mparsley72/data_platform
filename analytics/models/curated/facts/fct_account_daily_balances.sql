{#-
    A view: the rows already exist in the incremental model, and copying the
    largest table adds cost without adding logic.
-#}
{{ config(materialized='view') }}

select
    balances.account_id,
    balances.balance_date,
    accounts.branch_id,
    accounts.product_code,
    accounts.product_type,
    accounts.currency_code,
    balances.ending_balance,
    balances.net_activity_amount,
    balances.credit_amount,
    balances.debit_amount,
    balances.transaction_count

from {{ ref('tr_account_calculate_daily_balances') }} as balances
inner join {{ ref('ref_rna_accounts') }} as accounts
    on balances.account_id = accounts.account_id
