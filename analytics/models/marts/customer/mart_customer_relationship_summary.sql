with open_accounts as (

    select
        account_id,
        primary_customer_id as customer_id,
        product_family,
        open_date

    from {{ ref('dim_financial_accounts') }}

    where is_open
        and primary_customer_id is not null

),

latest_deposit_balances as (

    select
        account_id,
        max_by(ending_balance, balance_date) as current_balance

    from {{ ref('fct_account_daily_balances') }}
    group by account_id

),

latest_loan_positions as (

    select
        account_id,
        current_principal,
        days_past_due

    from {{ ref('fct_loan_daily_positions') }}

    qualify row_number() over (partition by account_id order by position_date desc) = 1

),

relationships as (

    select
        open_accounts.customer_id,
        min(open_accounts.open_date) as earliest_open_account_date,
        count_if(open_accounts.product_family = 'DEPOSIT') as open_deposit_account_count,
        count_if(open_accounts.product_family = 'LOAN') as open_loan_count,
        count_if(coalesce(dormancy.is_dormant, false)) as dormant_account_count,
        sum(coalesce(deposits.current_balance, 0)) as total_deposit_balance,
        sum(coalesce(loans.current_principal, 0)) as total_loan_principal,
        max(coalesce(loans.days_past_due, 0)) as max_days_past_due

    from open_accounts
    left join latest_deposit_balances as deposits
        on open_accounts.account_id = deposits.account_id
    left join latest_loan_positions as loans
        on open_accounts.account_id = loans.account_id
    left join {{ ref('tr_account_identify_dormant_accounts') }} as dormancy
        on open_accounts.account_id = dormancy.account_id
    group by open_accounts.customer_id

)

select
    customers.customer_id::varchar as customer_id,
    customers.party_id::varchar as party_id,
    customers.customer_type::varchar as customer_type,
    customers.customer_status::varchar as customer_status,
    relationships.earliest_open_account_date::date as earliest_open_account_date,
    coalesce(relationships.open_deposit_account_count, 0)::integer as open_deposit_account_count,
    coalesce(relationships.open_loan_count, 0)::integer as open_loan_count,
    coalesce(relationships.dormant_account_count, 0)::integer as dormant_account_count,
    coalesce(relationships.total_deposit_balance, 0)::number(18, 2) as total_deposit_balance,
    coalesce(relationships.total_loan_principal, 0)::number(18, 2) as total_loan_principal,
    coalesce(relationships.max_days_past_due, 0)::integer as max_days_past_due,
    case
        when relationships.customer_id is null then 'NO_OPEN_ACCOUNTS'
        when relationships.open_deposit_account_count > 0 and relationships.open_loan_count > 0 then 'DEPOSIT_AND_LOAN'
        when relationships.open_loan_count > 0 then 'LOAN_ONLY'
        else 'DEPOSIT_ONLY'
    end::varchar as relationship_type

from {{ ref('dim_customers') }} as customers
left join relationships
    on customers.customer_id = relationships.customer_id
