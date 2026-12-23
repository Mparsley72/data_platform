with opportunities as (

    select *
    from {{ ref('stg_salesforce__opportunity') }}
    where not is_deleted

),

accounts as (

    select
        account_id,
        account_name,
        account_type,
        industry
    from {{ ref('stg_salesforce__account') }}
    where not is_deleted

)

select
    opportunities.opportunity_id,
    opportunities.account_id,
    accounts.account_name,
    accounts.account_type,
    accounts.industry,
    opportunities.opportunity_name,
    opportunities.opportunity_stage,
    opportunities.amount,
    opportunities.currency_code,
    opportunities.probability_pct,
    opportunities.close_date,
    opportunities.is_closed,
    opportunities.is_won,
    opportunities.owner_id,
    opportunities.created_at,
    opportunities.updated_at

from opportunities
left join accounts
    on opportunities.account_id = accounts.account_id
