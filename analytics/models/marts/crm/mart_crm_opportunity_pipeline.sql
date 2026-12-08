select
    opportunity_stage,
    currency_code,
    count(*) as opportunity_count,
    sum(amount) as pipeline_amount,
    avg(probability_pct) as average_probability_pct,
    count_if(is_won) as won_opportunity_count,
    count_if(is_closed and not is_won) as lost_opportunity_count

from {{ ref('fct_opportunity') }}
group by
    opportunity_stage,
    currency_code
