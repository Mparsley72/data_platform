with balances as (

    select
        account_id,
        date_trunc('month', balance_date)::date as activity_month,
        balance_date,
        currency_code,
        ending_balance

    from {{ ref('fct_account_daily_balances') }}

),

monthly_balances as (

    select
        account_id,
        activity_month,
        currency_code,
        avg(ending_balance) as average_daily_balance,
        max_by(ending_balance, balance_date) as month_end_balance

    from balances
    group by account_id, activity_month, currency_code

),

monthly_transactions as (

    select
        account_id,
        date_trunc('month', effective_date)::date as activity_month,
        count_if(is_customer_initiated) as customer_transaction_count,
        sum(iff(transaction_category = 'DEPOSIT', signed_amount, 0)) as deposit_amount,
        sum(iff(transaction_category = 'CARD_PURCHASE', -signed_amount, 0)) as card_purchase_amount,
        sum(iff(transaction_category = 'FEE', -signed_amount, 0)) as fee_amount

    from {{ ref('fct_account_transactions') }}
    group by account_id, date_trunc('month', effective_date)::date

),

account_owners as (

    select
        account_id,
        primary_customer_id

    from {{ ref('dim_financial_accounts') }}

    where primary_customer_id is not null

)

select
    account_owners.primary_customer_id as customer_id,
    monthly_balances.activity_month,
    monthly_balances.currency_code,
    customers.customer_type,
    customers.customer_status,
    count(*) as deposit_account_count,
    sum(monthly_balances.month_end_balance) as month_end_balance,
    sum(monthly_balances.average_daily_balance)::number(18, 2) as average_daily_balance,
    sum(coalesce(monthly_transactions.customer_transaction_count, 0)) as customer_transaction_count,
    sum(coalesce(monthly_transactions.deposit_amount, 0)) as deposit_amount,
    sum(coalesce(monthly_transactions.card_purchase_amount, 0)) as card_purchase_amount,
    sum(coalesce(monthly_transactions.fee_amount, 0)) as fee_amount

from monthly_balances
inner join account_owners
    on monthly_balances.account_id = account_owners.account_id
inner join {{ ref('dim_customers') }} as customers
    on account_owners.primary_customer_id = customers.customer_id
left join monthly_transactions
    on monthly_balances.account_id = monthly_transactions.account_id
        and monthly_balances.activity_month = monthly_transactions.activity_month
group by
    account_owners.primary_customer_id,
    monthly_balances.activity_month,
    monthly_balances.currency_code,
    customers.customer_type,
    customers.customer_status
