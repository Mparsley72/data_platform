{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key=['account_id', 'balance_date'],
        cluster_by=['balance_date'],
        snowflake_warehouse=env_var('DBT_HEAVY_WAREHOUSE', 'ANALYTICS_MEDIUM_WH')
    )
}}

{#-
    Each incremental run rebuilds an account only from the earliest date that
    could have changed: the day after its last loaded balance, or the effective
    date of a transaction synced since the previous run if that is earlier.
    See ADR-007 for the reasoning and the cases this cannot detect.
-#}

with deposit_accounts as (

    select
        account_id,
        open_date,
        close_date

    from {{ ref('ref_rna_accounts') }}

    where product_family = 'DEPOSIT'

),

{# Read staging, not the classified model: a soft-deleted transaction also changes balances. #}
all_transactions as (

    select
        account_id,
        effective_date,
        fivetran_synced_at

    from {{ ref('stg_rna__account_transaction') }}

),

daily_activity as (

    select
        account_id,
        effective_date,
        sum(signed_amount) as net_activity_amount,
        sum(iff(signed_amount > 0, signed_amount, 0)) as credit_amount,
        sum(iff(signed_amount < 0, -signed_amount, 0)) as debit_amount,
        count(*) as transaction_count

    from {{ ref('tr_account_transaction_classify') }}
    group by account_id, effective_date

),

sync_watermark as (

    select max(fivetran_synced_at) as synced_through_at

    from all_transactions

),

activity_bounds as (

    select
        account_id,
        min(effective_date) as first_activity_date,
        max(effective_date) as last_activity_date

    from daily_activity
    group by account_id

),

account_ranges as (

    select
        deposit_accounts.account_id,
        least(
            deposit_accounts.open_date,
            coalesce(activity_bounds.first_activity_date, deposit_accounts.open_date)
        ) as first_balance_date,
        -- Interest and fee adjustments can post after an account closes.
        case
            when deposit_accounts.close_date is null then {{ business_date() }}
            else least(
                    {{ business_date() }},
                    greatest(
                        deposit_accounts.close_date,
                        coalesce(activity_bounds.last_activity_date, deposit_accounts.close_date)
                    )
                )
        end as last_balance_date

    from deposit_accounts
    left join activity_bounds
        on deposit_accounts.account_id = activity_bounds.account_id

),

{% if is_incremental() %}

loaded_accounts as (

    select
        account_id,
        max(balance_date) as last_loaded_date

    from {{ this }}
    group by account_id

),

changed_accounts as (

    select
        account_id,
        min(effective_date) as earliest_changed_date

    from all_transactions

    where fivetran_synced_at >= (select max(synced_through_at) from {{ this }})
    group by account_id

),

rebuild_windows as (

    select
        account_ranges.account_id,
        case
            when loaded_accounts.account_id is null then account_ranges.first_balance_date
            else greatest(
                    account_ranges.first_balance_date,
                    least(
                        dateadd(day, 1, loaded_accounts.last_loaded_date)::date,
                        coalesce(
                            changed_accounts.earliest_changed_date,
                            dateadd(day, 1, loaded_accounts.last_loaded_date)::date
                        )
                    )
                )
        end as window_start_date,
        account_ranges.last_balance_date as window_end_date

    from account_ranges
    left join loaded_accounts
        on account_ranges.account_id = loaded_accounts.account_id
    left join changed_accounts
        on account_ranges.account_id = changed_accounts.account_id

),

opening_balances as (

    select
        rebuild_windows.account_id,
        prior_balances.ending_balance as opening_balance

    from rebuild_windows
    inner join {{ this }} as prior_balances
        on rebuild_windows.account_id = prior_balances.account_id
            and prior_balances.balance_date = dateadd(day, -1, rebuild_windows.window_start_date)

),

{% else %}

rebuild_windows as (

    select
        account_id,
        first_balance_date as window_start_date,
        last_balance_date as window_end_date

    from account_ranges

),

opening_balances as (

    select
        account_id,
        0 as opening_balance

    from rebuild_windows

),

{% endif %}

account_days as (

    select
        rebuild_windows.account_id,
        calendar_dates.calendar_date as balance_date

    from rebuild_windows
    inner join {{ ref('ref_calendar_dates') }} as calendar_dates
        on calendar_dates.calendar_date between rebuild_windows.window_start_date and rebuild_windows.window_end_date

)

select
    account_days.account_id,
    account_days.balance_date,
    (
        coalesce(opening_balances.opening_balance, 0)
        + sum(coalesce(daily_activity.net_activity_amount, 0)) over (
            partition by account_days.account_id
            order by account_days.balance_date
            rows between unbounded preceding and current row
        )
    )::number(18, 2) as ending_balance,
    coalesce(daily_activity.net_activity_amount, 0)::number(18, 2) as net_activity_amount,
    coalesce(daily_activity.credit_amount, 0)::number(18, 2) as credit_amount,
    coalesce(daily_activity.debit_amount, 0)::number(18, 2) as debit_amount,
    coalesce(daily_activity.transaction_count, 0) as transaction_count,
    sync_watermark.synced_through_at

from account_days
cross join sync_watermark
left join opening_balances
    on account_days.account_id = opening_balances.account_id
left join daily_activity
    on account_days.account_id = daily_activity.account_id
        and account_days.balance_date = daily_activity.effective_date
