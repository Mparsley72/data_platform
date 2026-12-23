-- The daily balance model is incremental and carries balances forward, so a
-- missed change would persist silently. Compare each account's latest balance
-- with the full transaction history. Any row returned means the account needs a
-- rebuild; see ADR-007.
with latest_balances as (

    select
        account_id,
        balance_date,
        ending_balance

    from {{ ref('tr_account_calculate_daily_balances') }}

    qualify row_number() over (partition by account_id order by balance_date desc) = 1

),

transaction_totals as (

    select
        latest_balances.account_id,
        sum(coalesce(transactions.signed_amount, 0)) as expected_balance

    from latest_balances
    left join {{ ref('tr_account_transaction_classify') }} as transactions
        on latest_balances.account_id = transactions.account_id
            and latest_balances.balance_date >= transactions.effective_date
    group by latest_balances.account_id

)

select
    latest_balances.account_id,
    latest_balances.balance_date,
    latest_balances.ending_balance,
    transaction_totals.expected_balance

from latest_balances
inner join transaction_totals
    on latest_balances.account_id = transaction_totals.account_id

where latest_balances.ending_balance <> transaction_totals.expected_balance
