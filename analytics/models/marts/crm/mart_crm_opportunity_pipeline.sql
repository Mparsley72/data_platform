{{ configure_dynamic_table('1 hour') }}

select
    opportunity_stage,
    currency_code,
    count(*) as opportunity_count,
    sum(iff(is_closed, 0, coalesce(amount, 0))) as open_pipeline_amount,
    sum(iff(is_closed, 0, coalesce(amount, 0) * coalesce(probability_pct, 0) / 100))::number(18, 2)
        as weighted_pipeline_amount,
    sum(iff(is_won, coalesce(amount, 0), 0)) as won_amount,
    count_if(not is_closed) as open_opportunity_count,
    count_if(is_won) as won_opportunity_count,
    count_if(is_closed and not is_won) as lost_opportunity_count

from {{ ref('fct_opportunities') }}
group by opportunity_stage, currency_code
