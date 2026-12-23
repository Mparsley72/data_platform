{{ configure_dynamic_table('1 hour') }}

select
    balances.balance_date,
    balances.branch_id,
    branches.branch_name,
    branches.region_name,
    balances.product_type,
    balances.currency_code,
    count(*) as account_count,
    sum(balances.ending_balance) as total_ending_balance,
    sum(balances.net_activity_amount) as net_activity_amount,
    count_if(balances.ending_balance < 0) as overdrawn_account_count

from {{ ref('fct_account_daily_balances') }} as balances
left join {{ ref('dim_branches') }} as branches
    on balances.branch_id = branches.branch_id
group by
    balances.balance_date,
    balances.branch_id,
    branches.branch_name,
    branches.region_name,
    balances.product_type,
    balances.currency_code
