{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key=['account_id', 'position_date'],
        cluster_by=['position_date']
    )
}}

select
    positions.account_id,
    positions.position_date,
    accounts.branch_id,
    accounts.product_code,
    accounts.product_type,
    accounts.currency_code,
    positions.dealer_org_id,
    positions.original_principal,
    positions.current_principal,
    positions.interest_rate,
    positions.past_due_amount,
    positions.days_past_due,
    positions.delinquency_bucket,
    positions.is_non_accrual,
    positions.is_charged_off

from {{ ref('tr_loan_calculate_daily_delinquency') }} as positions
inner join {{ ref('ref_rna_accounts') }} as accounts
    on positions.account_id = accounts.account_id

where positions.position_date <= coalesce(accounts.close_date, positions.position_date)
{% if is_incremental() %}
and positions.position_date >= (
    select
        coalesce(
            dateadd(day, -{{ var('loan_position_lookback_days') }}, max(position_date)),
            '{{ var("calendar_start_date") }}'::date
        )
    from {{ this }}
)
{% endif %}
