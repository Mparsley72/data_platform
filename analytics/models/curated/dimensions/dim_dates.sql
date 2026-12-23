select
    calendar_date as date_day,
    date_trunc('week', calendar_date)::date as week_start_date,
    date_trunc('month', calendar_date)::date as month_start_date,
    last_day(calendar_date, 'month') as month_end_date,
    date_trunc('quarter', calendar_date)::date as quarter_start_date,
    year(calendar_date) as calendar_year,
    quarter(calendar_date) as calendar_quarter,
    month(calendar_date) as calendar_month,
    monthname(calendar_date) as month_name,
    dayofweekiso(calendar_date) as iso_day_of_week,
    dayofweekiso(calendar_date) >= 6 as is_weekend,
    calendar_date = last_day(calendar_date, 'month') as is_month_end

from {{ ref('ref_calendar_dates') }}
