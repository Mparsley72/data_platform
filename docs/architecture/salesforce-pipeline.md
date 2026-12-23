# Salesforce pipeline

```mermaid
flowchart LR
    account[stg account] --> enrich[tr_opportunity_enrich_account]
    opp[stg opportunity] --> enrich
    hist[stg opportunity_history] --> dur[tr_opportunity_calculate_stage_durations]
    account --> dimacc[dim_salesforce_accounts]
    user[stg user] --> dimuser[dim_salesforce_users]
    enrich --> fct[fct_opportunities]
    enrich --> stage[fct_opportunity_stage_history]
    dur --> stage
    fct --> pipe[mart_crm_opportunity_pipeline]
    stage --> vel[mart_crm_stage_velocity]
    fct --> sem[semantic_crm_opportunity_pipeline]
    dimacc --> sem
    fct --> acq[mart_crm_customer_acquisition]
    lead[stg lead] --> acq
    dimuser --> acq
    map[map_party_source_identity] --> acq

    classDef dynamic stroke-width:3px
    class dimacc,dimuser,fct,stage,pipe,vel dynamic
```

Thick borders mark Dynamic Tables.

## Refresh

In production, Snowflake keeps the facts and dimensions within 30 minutes of the source and the marts within an hour. No dbt schedule is involved. `mart_crm_customer_acquisition` needs RNA data, so it is built by the daily RNA job. ADR-010 explains the split.

## Currency

Opportunity amounts stay in the currency of the record. `mart_crm_opportunity_pipeline` includes the currency in its grain, so it never adds dollars to euros. A combined figure needs exchange rates and a policy for which day's rate applies.

## History

- **Stage changes** come from Salesforce's own `OpportunityHistory`, which records them as they happen. A snapshot would see only the state at each run.
- **Everything else** is current state. Past values of an account's industry or owner are not kept.

## Deletions

Staging keeps deleted records and flags them. `fct_opportunities` and `dim_salesforce_accounts` exclude them. `dim_salesforce_users` keeps deactivated users, so an old opportunity still has a named owner.
