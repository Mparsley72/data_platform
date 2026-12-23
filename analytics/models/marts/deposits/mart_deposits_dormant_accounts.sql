{# Reads the intermediate dormancy model: it is a work queue for one team, not a reusable curated product. #}
with latest_balances as (

    select
        account_id,
        max_by(ending_balance, balance_date) as current_balance

    from {{ ref('fct_account_daily_balances') }}
    group by account_id

)

select
    dormancy.account_id,
    accounts.primary_customer_id as customer_id,
    customers.display_name as customer_name,
    branches.branch_name,
    branches.state_code,
    accounts.product_type,
    accounts.currency_code,
    latest_balances.current_balance,
    dormancy.last_customer_activity_date,
    dormancy.days_inactive

from {{ ref('tr_account_identify_dormant_accounts') }} as dormancy
inner join {{ ref('dim_financial_accounts') }} as accounts
    on dormancy.account_id = accounts.account_id
left join {{ ref('dim_customers') }} as customers
    on accounts.primary_customer_id = customers.customer_id
left join {{ ref('dim_branches') }} as branches
    on accounts.branch_id = branches.branch_id
left join latest_balances
    on dormancy.account_id = latest_balances.account_id

where dormancy.is_dormant
