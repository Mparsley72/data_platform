{{ configure_dynamic_table('30 minutes') }}

select
    opportunity_id,
    account_id,
    account_name,
    account_type,
    industry,
    opportunity_name,
    opportunity_stage,
    amount,
    currency_code,
    probability_pct,
    close_date,
    is_closed,
    is_won,
    owner_id,
    created_at,
    updated_at

from {{ ref('tr_opportunity_enrich_account') }}
