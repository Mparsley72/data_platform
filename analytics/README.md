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

Install a compatible `dbt-snowflake` adapter and configure a local profile outside version control. `profiles.yml.example` is a starting point for browser-based SSO; copy it to `~/.dbt/profiles.yml` and adapt authentication to the organization's policy. Do not commit credentials or account identifiers.

The default model warehouse is `ANALYTICS_SMALL_WH`. Set `DBT_DEFAULT_WAREHOUSE` to override it locally; individual models may use the native `snowflake_warehouse` config for a justified exception.

## Reference pipeline

The Salesforce example includes source contracts and a representative Account, Contact, and Opportunity path through staging, intermediate, curated, and the CRM mart. Its assumptions and model grains are documented in [Salesforce example pipeline](../docs/architecture/salesforce-example-pipeline.md).

This is a reference implementation, not a connected pipeline. No sample customer data, live source, or successful warehouse execution is implied.
