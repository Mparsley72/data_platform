# Salesforce reference pipeline

This example demonstrates the intended model architecture without requiring a Salesforce org, Fivetran destination, Snowflake account, or live data.

## Lineage

```text
Fivetran Salesforce replication (assumed contract)
  ├── account      -> stg_salesforce__account
  ├── contact      -> stg_salesforce__contact
  └── opportunity  -> stg_salesforce__opportunity
                           |
                           v
                 tr_opportunity_enrich_account
                           |
             ┌─────────────┴──────────────┐
             v                            v
         dim_account                fct_opportunity
                                          |
                                          v
                           mart_crm_opportunity_pipeline
```

The current example fact uses the intermediate model as its input. The account dimension is independently available for consumers that need account attributes. This avoids forcing an unnecessary join through the dimension just to satisfy a layer diagram.

## Grain and currency

- `dim_account`: one row per active Salesforce Account.
- `fct_opportunity`: one row per active Salesforce Opportunity.
- `mart_crm_opportunity_pipeline`: one row per opportunity stage and currency code.

Opportunity amounts remain in their source currency. The mart includes currency in its grouping grain, so it does not imply that amounts in different currencies can be added together. A governed FX model and conversion policy would be required for a consolidated currency view.

## Deletion semantics

Staging models retain Fivetran's deletion marker and sync timestamp. Current-state intermediate and curated models exclude deleted source records. This is not a historical SCD Type 2 implementation. If historical state is required, add a dbt snapshot or a separately retained change-history model before relying on current-state tables.

## Assumptions and validation

The source contract assumes lowercase replicated table and column names, the Salesforce Account, Contact, and Opportunity objects, and Fivetran metadata columns `_fivetran_deleted` and `_fivetran_synced`. These assumptions are documented examples, not verified facts about a connected source. Confirm actual connector naming, selected objects, enabled Salesforce features, and destination schema before deployment.

No sample customer records or invented production data are included.
