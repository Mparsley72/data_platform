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
    fct --> sem[semantic_crm_opportunity_pipeline]
    dimacc --> sem
    fct --> acq[mart_crm_customer_acquisition]
    lead[stg lead] --> acq
    dimuser --> acq
    map[map_party_source_identity] --> acq
```

## Currency

Opportunity amounts stay in the currency of the record. `mart_crm_opportunity_pipeline` includes the currency in its grain, so it never adds dollars to euros. A combined figure needs exchange rates and a policy for which day's rate applies.

## History

- **Stage changes** come from Salesforce's own `OpportunityHistory`, which records them as they happen. A snapshot would see only the state at each run.
- **Everything else** is current state. Past values of an account's industry or owner are not kept.

## Deletions

Staging keeps deleted records and flags them. `fct_opportunities` and `dim_salesforce_accounts` exclude them. `dim_salesforce_users` keeps deactivated users, so an old opportunity still has a named owner.
