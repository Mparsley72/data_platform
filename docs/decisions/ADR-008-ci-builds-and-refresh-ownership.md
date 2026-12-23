# ADR-008: CI Builds and Refresh Ownership

- **Status:** Accepted; sections 4 to 6 superseded by [ADR-010](ADR-010-dynamic-tables-for-salesforce-and-daily-rna.md)
- **Date:** 2026-12-23
- **Related areas:** dbt Cloud, GitHub Actions, Dynamic Tables, Semantic Views

## Context

ADR-001 calls for state-aware pull-request builds with `--empty` and notes that incremental models and Dynamic Tables need special attention. It also leaves open who refreshes a Dynamic Table: dbt or Snowflake.

## Decisions

### 1. Three stages, each answering a different question

| Stage | Question | Data |
|---|---|---|
| GitHub Actions | Is the code well formed, and does it follow the conventions? | No connection |
| dbt Cloud pull request | Does Snowflake accept every modified model, and does the logic pass its unit tests? | Zero rows |
| dbt Cloud stage build | Do real rows satisfy the data tests? | Full |

Data tests pass trivially on empty tables, so a green pull request says nothing about data quality. That is what the stage build is for, and why `main` is reachable only through `stage`.

### 2. Run unit tests after the pull-request build, and only there

A unit test that mocks `this` fails when the table does not exist, and in a new pull-request schema it never does. The job therefore builds the modified models with `--empty` and without unit tests, then runs the unit tests.

Unit tests use fixed inputs, so repeating them on stage or in production would cost compute and prove nothing new. Those jobs exclude them.

An empty build leaves incremental tables that exist but contain no rows. Every incremental filter must handle an empty table: `>= (select max(...))` compares with null and would never load anything.

### 3. Keep Semantic Views compatible with `--empty`

With `--empty`, dbt turns `ref()` into a subquery with `limit 0`. The `TABLES` clause of a Semantic View accepts only a relation name, so these models call `ref(...).render()`.

### 4. In production, Snowflake refreshes Dynamic Tables

`configure_dynamic_table` sets a target lag in production and disables the scheduler everywhere else, so lower environments pay for a refresh only when dbt runs. The hourly job uses the `scheduled_build` selector, which leaves Dynamic Tables out. Deployments still include them, because dbt has to apply a changed definition.

### 5. Use Dynamic Tables only for final aggregates

Both Dynamic Tables are marts that nothing else reads. Business logic, contracts, and unit tests stay in ordinary models. dbt does not support contracts on Dynamic Tables.

`mart_deposits_daily_balances_by_branch` ultimately reads an incremental table, so Snowflake can refresh it incrementally. `mart_crm_opportunity_pipeline` reads a table that dbt replaces on each run, which forces a full refresh. That is acceptable at the volume of a sales pipeline and would not be for transactions.

### 6. Stale sources stop the hourly job

The job starts with `dbt source freshness`. If a source is more than six hours behind, the job fails before building. Consumers keep the last good tables, and the failure alert tells the team why.

## Consequences

- Pull-request builds are fast and cost almost nothing, but they cannot find data problems.
- Production deploys only modified models, so it depends on a successful earlier run for its state.
- A Dynamic Table can fail to refresh between dbt runs without failing a dbt job. It needs its own monitoring in Snowflake.
