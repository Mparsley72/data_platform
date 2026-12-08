# Analytics dbt Project

All dbt code and configuration lives in this directory.

## Project conventions

- Snowflake is the only target warehouse.
- Model folders are `staging`, `intermediate`, `curated`, and `marts`.
- Staging and source-specific intermediate models are grouped by source system.
- Curated contains only dimensions, facts, and intentional OBTs.
- Marts are grouped by consuming business domain.
- One colocated properties YAML file per model.
- Use `source()` and `ref()` for all declared dependencies.

## Local setup

Install a dbt-snowflake version compatible with the project and configure a local dbt profile outside version control. Do not commit credentials or account identifiers.

The default model warehouse is `ANALYTICS_SMALL_WH`. Set `DBT_DEFAULT_WAREHOUSE` to override it locally; individual models may use the native `snowflake_warehouse` config for a justified exception.

The initial project intentionally has no fabricated source data and no claims of successful warehouse execution. Connector schemas and model SQL will be added against verified Fivetran source contracts.
