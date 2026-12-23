# ADR-010: Dynamic Tables for Salesforce, Daily Batch for RNA

- **Status:** Accepted
- **Date:** 2026-12-23
- **Supersedes:** ADR-008 sections 4 to 6, and the environment list in ADR-001 section 2
- **Related areas:** Dynamic Tables, dbt Cloud jobs, Snowflake environments

## Context

ADR-008 limited Dynamic Tables to final marts and rebuilt everything else hourly. That treated two different sources the same way:

- **Salesforce** changes all day, and sales teams act on it within the hour. Its models are joins, filters, and aggregates over current state.
- **RNA** settles once a day. Its models carry balances forward, build snapshots, and must reconcile before anyone sees them.

The pipeline mart had a one-hour target lag, but it read a fact table that only the dbt job refreshed. Its real freshness was the job's.

## Decisions

### 1. Salesforce curated models and marts are Dynamic Tables

| Model | Target lag in production |
|---|---|
| `dim_salesforce_accounts`, `dim_salesforce_users` | 30 minutes |
| `fct_opportunities`, `fct_opportunity_stage_history` | 30 minutes |
| `mart_crm_opportunity_pipeline`, `mart_crm_stage_velocity` | 1 hour |

Fivetran syncs every 15 minutes, so a shorter lag would mostly find nothing new. Facts have their own lag instead of `DOWNSTREAM` because the Semantic View and `mart_crm_customer_acquisition` read them directly.

Staging and `tr_` models remain views. Snowflake reads through them to the raw tables, and they keep their unit tests.

### 2. RNA runs once a day in dbt

The `Production RNA daily` job checks RNA freshness, then builds the `rna_daily` selector: snapshots, incremental models, marts, and tests. A failed step stops the job, so the last good tables stay in place.

RNA models are not Dynamic Tables, for three reasons:

- Snapshots record what was true at a run. A Dynamic Table holds only the current result of its query.
- The balance model reads its own earlier rows, which a Dynamic Table cannot do.
- A dbt test can stop a bad build from reaching the next model. A Dynamic Table publishes whatever its query returns.

`mart_deposits_daily_balances_by_branch` is the exception. It is a plain aggregate at the end of the chain, and Snowflake updates only the days that changed.

Models that combine both sources, such as `mart_crm_customer_acquisition`, run with RNA because they can be no fresher than it.

### 3. Dynamic Tables are tested and monitored separately

Nothing in a dbt build notices what Snowflake does between runs.

- `Production Dynamic Table checks` runs their data tests and the Salesforce freshness check every four hours.
- A Snowflake alert emails the platform team within the hour when a refresh fails.

### 4. Terraform turns on change tracking for the Salesforce sources

Incremental refresh needs change tracking on every source table. Snowflake enables it automatically only when the owner of the Dynamic Table also owns the source. Fivetran owns these tables, so Terraform enables it for the tables listed in `raw_tables.yml`.

### 5. Refreshes use their own warehouse

Production refreshes run on `DYNAMIC_TABLE_WH`, so they never wait behind the daily build and their cost is visible. Other environments use the small warehouse, where dbt triggers each refresh.

### 6. Environments are DEV, UAT, TEST, and PROD

| Database | Used for | Build |
|---|---|---|
| `ANALYTICS_DEV` | Developer workspaces | On demand |
| `ANALYTICS_UAT` | Pull requests into `stage` | `state:modified+` with `--empty`, one schema per pull request |
| `ANALYTICS_TEST` | The `stage` branch | Full, with data tests |
| `ANALYTICS_PROD` | The `main` branch | Modified models on merge, RNA daily |

`ANALYTICS_UAT` replaces `ANALYTICS_CI`. Pull-request schemas no longer share a database with the stage build.

## Consequences

- Sales reporting trails Salesforce by about an hour at most, without an hourly dbt job.
- Dynamic Tables cannot have dbt contracts, and changing their SQL reinitializes them.
- If Fivetran drops and recreates a raw table, change tracking is lost and refreshes fail until Terraform is applied again. The alert catches this.
- A bad Salesforce value is visible until the next check, up to four hours later.
- Snapshots now observe RNA once a day. Changes that are reversed within a day are not recorded.
