# Data Platform

A Snowflake analytics platform for a bank that sells through Salesforce and services customers in a core banking system. It covers ingestion, transformation, governance, and CI/CD as code: Fivetran, dbt, Snowflake, and Terraform.

**This is a reference implementation.** It reflects how I design and build data platforms, but the business, source schemas, and environments are invented, and it has never been deployed to a live Snowflake, Fivetran, or dbt Cloud account.

## Architecture

```mermaid
flowchart LR
    rna[(RNA core banking<br/>SQL Server)] -->|Fivetran, 15 min| raw
    sf[(Salesforce)] -->|Fivetran, 15 min| raw
    subgraph Snowflake
        raw[RAW] --> stg[Staging] --> int[Intermediate] --> cur[Curated]
        stg --> snap[Snapshots] --> int
        cur --> marts[Marts and<br/>Semantic Views]
        cur --> integ[Integrations]
    end
    marts --> bi[Analysts and BI]
    integ -->|Reverse ETL| crm[(Salesforce)]
```

The central problem is that a Salesforce Account, an RNA customer, and a bank account are three different things. The platform keeps them separate and joins them only through a stewarded identity map.

## Where to look

| If you want to see | Start here |
|---|---|
| Incremental modeling with late-arriving data | [`tr_account_calculate_daily_balances`](analytics/models/intermediate/rna/tr_account_calculate_daily_balances.sql) and [ADR-007](docs/decisions/ADR-007-incremental-processing-and-history.md) |
| History built from SCD Type 2 snapshots | [`tr_loan_calculate_daily_delinquency`](analytics/models/intermediate/rna/tr_loan_calculate_daily_delinquency.sql) |
| Cross-system identity | [`map_party_source_identity`](analytics/models/intermediate/party/map_party_source_identity.sql) and [ADR-006](docs/decisions/ADR-006-salesforce-rna-party-identity-and-activation.md) |
| Unit tests for business rules | [`tr_account_identify_dormant_accounts`](analytics/models/intermediate/rna/tr_account_identify_dormant_accounts.yml) |
| Semantic Views with a semi-additive metric | [`semantic_deposits_daily_balances`](analytics/models/marts/deposits/semantic_deposits_daily_balances.sql) |
| PII tagging and masking | [`governance.tf`](terraform/snowflake/governance.tf) and [ADR-009](docs/decisions/ADR-009-pii-classification-and-masking.md) |
| Dynamic Tables and when not to use them | [ADR-010](docs/decisions/ADR-010-dynamic-tables-for-salesforce-and-daily-rna.md) |
| YAML-driven Terraform with access tests | [`roles.yml`](terraform/snowflake/config/roles.yml), [`roles.tf`](terraform/snowflake/roles.tf), and [`access_model.tftest.hcl`](terraform/snowflake/tests/access_model.tftest.hcl) |
| CI/CD and job design | [`jobs.yml`](terraform/dbt_cloud/config/jobs.yml) and [ADR-008](docs/decisions/ADR-008-ci-builds-and-refresh-ownership.md) |
| Enforcing conventions in CI | [`scripts/ci`](scripts/ci/README.md) |

## How it runs

| Trigger | Where | What |
|---|---|---|
| Pull request into `stage` | `ANALYTICS_UAT` | Empty build of modified models, then unit tests |
| Merge to `stage` | `ANALYTICS_TEST` | Full build with data tests |
| Merge to `main` | `ANALYTICS_PROD` | Modified models |
| Daily | `ANALYTICS_PROD` | RNA freshness, snapshots, models, and tests |
| Continuous | `ANALYTICS_PROD` | Snowflake refreshes the Salesforce Dynamic Tables |

## Data products

| Domain | Product | Answers |
|---|---|---|
| Deposits | `mart_deposits_daily_balances_by_branch` | How are balances moving by branch and product? |
| Deposits | `mart_deposits_dormant_accounts` | Which accounts have passed the dormancy threshold and need outreach? |
| Lending | `mart_lending_delinquency_by_month` | How much principal is past due, and in which bucket? |
| Customer | `mart_customer_relationship_summary` | What does each customer hold with the bank today? |
| CRM | `mart_crm_opportunity_pipeline` | What is in the sales pipeline? |
| CRM | `mart_crm_stage_velocity` | Where do opportunities stall? |
| CRM | `mart_crm_customer_acquisition` | Which converted leads became bank customers, and how long did it take? |
| Salesforce | `salesforce__account_customer_status`, `salesforce__contact_customer_status` | Is this CRM record already a customer? |

## Repository layout

- [`analytics/`](analytics/README.md): the dbt project.
- [`terraform/`](terraform/README.md): Snowflake, Fivetran, and dbt Cloud, each with its own root module.
- [`docs/decisions/`](docs/decisions/README.md): architecture decision records.
- [`docs/architecture/`](docs/architecture/): design notes for the main pipelines.
- [`scripts/ci/`](scripts/ci/README.md): checks that enforce the conventions.

Changes move from `feature/<short-description>` to `stage` to `main`.

## Next steps

- Foreign exchange rates, so pipeline and balances can be reported in one currency.
- Dealer performance: loan volume and delinquency by originating dealership.
- Row access policies for branch-level reporting.
