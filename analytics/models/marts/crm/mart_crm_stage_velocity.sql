{{ configure_dynamic_table('1 hour') }}

select
    opportunity_stage,
    currency_code,
    count(*) as stage_entry_count,
    count(distinct opportunity_id) as opportunity_count,
    count_if(exited_at is null) as currently_in_stage_count,
    avg(days_in_stage)::number(10, 1) as average_days_in_stage,
    max(days_in_stage) as longest_days_in_stage,
    sum(coalesce(amount_at_entry, 0)) as amount_entered

from {{ ref('fct_opportunity_stage_history') }}
group by opportunity_stage, currency_code
