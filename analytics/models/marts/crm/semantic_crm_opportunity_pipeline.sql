{{ config(materialized='semantic_view', create_or_alter=true) }}

{#- render() keeps the plain relation name when dbt runs with the empty flag, which
    otherwise wraps ref() in a subquery that TABLES does not accept. -#}
TABLES (
    opportunities AS {{ ref('fct_opportunities').render() }}
        PRIMARY KEY (opportunity_id)
        COMMENT = 'One row per active Salesforce Opportunity',
    accounts AS {{ ref('dim_salesforce_accounts').render() }}
        PRIMARY KEY (account_id)
        COMMENT = 'Salesforce Accounts, not bank accounts'
)
RELATIONSHIPS (
    opportunity_account AS opportunities (account_id) REFERENCES accounts
)
FACTS (
    opportunities.open_amount AS IFF(opportunities.is_closed, 0, opportunities.amount),
    opportunities.weighted_open_amount AS IFF(opportunities.is_closed, 0, opportunities.amount * opportunities.probability_pct / 100)
)
DIMENSIONS (
    opportunities.stage AS opportunities.opportunity_stage,
    opportunities.currency AS opportunities.currency_code
        COMMENT = 'Always group or filter by currency before summing amounts',
    opportunities.expected_close_date AS opportunities.close_date,
    accounts.account_industry AS accounts.industry
)
METRICS (
    opportunities.opportunity_count AS COUNT(opportunities.opportunity_id),
    opportunities.open_pipeline_amount AS SUM(opportunities.open_amount),
    opportunities.weighted_pipeline_amount AS SUM(opportunities.weighted_open_amount),
    opportunities.win_rate AS DIV0(COUNT_IF(opportunities.is_won), COUNT_IF(opportunities.is_closed))
        COMMENT = 'Won opportunities divided by all closed opportunities'
)
COMMENT = 'Salesforce opportunity pipeline'
