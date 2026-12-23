{{ configure_dynamic_table('30 minutes') }}

select
    stages.opportunity_history_id,
    stages.opportunity_id,
    opportunities.account_id,
    opportunities.owner_id,
    stages.opportunity_stage,
    stages.previous_stage,
    stages.stage_sequence,
    stages.amount_at_entry,
    opportunities.currency_code,
    stages.probability_pct_at_entry,
    stages.entered_at,
    stages.exited_at,
    stages.days_in_stage

from {{ ref('tr_opportunity_calculate_stage_durations') }} as stages
inner join {{ ref('tr_opportunity_enrich_account') }} as opportunities
    on stages.opportunity_id = opportunities.opportunity_id
