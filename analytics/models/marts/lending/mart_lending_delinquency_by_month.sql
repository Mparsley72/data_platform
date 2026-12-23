with latest_position as (

    select max(position_date) as latest_position_date

    from {{ ref('fct_loan_daily_positions') }}

),

-- Month ends, plus the latest day so the current month is visible.
reporting_positions as (

    select positions.*

    from {{ ref('fct_loan_daily_positions') }} as positions
    inner join {{ ref('dim_dates') }} as dates
        on positions.position_date = dates.date_day
    cross join latest_position

    where not positions.is_charged_off
        and (
            dates.is_month_end
            or positions.position_date = latest_position.latest_position_date
        )

),

bucket_totals as (

    select
        positions.position_date,
        branches.region_name,
        positions.product_type,
        positions.currency_code,
        positions.delinquency_bucket,
        count(*) as loan_count,
        sum(positions.current_principal) as outstanding_principal,
        sum(positions.past_due_amount) as past_due_amount,
        sum(iff(positions.is_non_accrual, positions.current_principal, 0)) as non_accrual_principal

    from reporting_positions as positions
    left join {{ ref('dim_branches') }} as branches
        on positions.branch_id = branches.branch_id
    group by
        positions.position_date,
        branches.region_name,
        positions.product_type,
        positions.currency_code,
        positions.delinquency_bucket

)

select
    bucket_totals.position_date,
    bucket_totals.region_name,
    bucket_totals.product_type,
    bucket_totals.currency_code,
    bucket_totals.delinquency_bucket,
    buckets.sort_order as bucket_sort_order,
    bucket_totals.loan_count,
    bucket_totals.outstanding_principal,
    bucket_totals.past_due_amount,
    bucket_totals.non_accrual_principal,
    div0(
        bucket_totals.outstanding_principal,
        sum(bucket_totals.outstanding_principal) over (
            partition by
                bucket_totals.position_date,
                bucket_totals.region_name,
                bucket_totals.product_type,
                bucket_totals.currency_code
        )
    ) as share_of_principal

from bucket_totals
left join {{ ref('ref_delinquency_buckets') }} as buckets
    on bucket_totals.delinquency_bucket = buckets.delinquency_bucket
