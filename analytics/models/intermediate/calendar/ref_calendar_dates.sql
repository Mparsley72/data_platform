{{ config(materialized='table') }}

{#- generator() needs a constant row count, so over-generate and trim. -#}
with offsets as (

    select row_number() over (order by seq4()) - 1 as day_offset

    from table(generator(rowcount => 10000))

),

dates as (

    select dateadd(day, day_offset, '{{ var("calendar_start_date") }}'::date)::date as calendar_date

    from offsets

)

select calendar_date

from dates

where calendar_date <= '{{ var("calendar_end_date") }}'::date
