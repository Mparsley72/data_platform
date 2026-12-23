with history as (

    select
        opportunity_history_id,
        opportunity_id,
        opportunity_stage,
        amount,
        probability_pct,
        changed_at

    from {{ ref('stg_salesforce__opportunity_history') }}

    where not is_deleted

),

-- Salesforce also writes a history row when only the amount, probability, or
-- close date changes. Keep the rows where the stage itself moved.
stage_entries as (

    select *

    from history

    qualify opportunity_stage is distinct from lag(opportunity_stage) over (
            partition by opportunity_id
            order by changed_at, opportunity_history_id
        )

)

select
    opportunity_history_id,
    opportunity_id,
    opportunity_stage,
    lag(opportunity_stage) over (
        partition by opportunity_id
        order by changed_at, opportunity_history_id
    ) as previous_stage,
    row_number() over (
        partition by opportunity_id
        order by changed_at, opportunity_history_id
    ) as stage_sequence,
    amount as amount_at_entry,
    probability_pct as probability_pct_at_entry,
    changed_at as entered_at,
    lead(changed_at) over (
        partition by opportunity_id
        order by changed_at, opportunity_history_id
    ) as exited_at,
    datediff(day, entered_at, exited_at) as days_in_stage

from stage_entries
