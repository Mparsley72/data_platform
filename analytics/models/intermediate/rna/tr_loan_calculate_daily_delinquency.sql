with loan_versions as (

    select
        account_id,
        dealer_org_id,
        original_principal,
        current_principal,
        interest_rate,
        next_due_date,
        past_due_amount,
        is_non_accrual,
        charge_off_date,
        dbt_valid_from,
        dbt_valid_to

    from {{ ref('snap_rna__loan') }}

    where not is_deleted

),

position_dates as (

    select calendar_date as position_date

    from {{ ref('ref_calendar_dates') }}

    where calendar_date <= {{ business_date() }}

),

-- The version open at the end of each day. Versions do not overlap, so this
-- yields at most one row per loan per day.
daily_versions as (

    select
        position_dates.position_date,
        loan_versions.*,
        iff(
            loan_versions.past_due_amount > 0,
            greatest(datediff(day, loan_versions.next_due_date, position_dates.position_date), 0),
            0
        ) as days_past_due

    from loan_versions
    inner join position_dates
        on loan_versions.dbt_valid_from < dateadd(day, 1, position_dates.position_date)
            and (
                loan_versions.dbt_valid_to is null
                or loan_versions.dbt_valid_to >= dateadd(day, 1, position_dates.position_date)
            )

)

select
    daily_versions.account_id,
    daily_versions.position_date,
    daily_versions.dealer_org_id,
    daily_versions.original_principal,
    daily_versions.current_principal,
    daily_versions.interest_rate,
    daily_versions.next_due_date,
    daily_versions.past_due_amount,
    daily_versions.days_past_due,
    buckets.delinquency_bucket,
    daily_versions.is_non_accrual,
    coalesce(daily_versions.charge_off_date <= daily_versions.position_date, false) as is_charged_off

from daily_versions
left join {{ ref('ref_delinquency_buckets') }} as buckets
    on daily_versions.days_past_due between buckets.min_days_past_due and buckets.max_days_past_due
