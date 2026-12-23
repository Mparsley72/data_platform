# Analytics dbt project

dbt Core 1.12 or later on Snowflake.

## Layers

| Layer | Holds | Prefixes | Default materialization |
|---|---|---|---|
| `staging` | One model per source table: renaming, casting, deletion flags | `stg_` | View |
| `intermediate` | Reusable logic, reference data, and mappings | `tr_`, `ref_`, `map_` | View |
| `curated` | Conformed dimensions, facts, and one deliberate OBT | `dim_`, `fct_`, `obt_` | Table; Dynamic Table for Salesforce |
| `marts` | Data products for a business domain | `mart_`, `semantic_` | Table or Dynamic Table |
| `integrations` | Outbound contracts for other systems | `<destination>__` | Table |

Each model has a properties file with the same name. CI enforces both rules.

## Configuration

| File | Purpose |
|---|---|
| `dbt_project.yml` | Layer defaults |
| `vars.yml` | Business thresholds and runtime values, such as the dormancy period |
| `selectors.yml` | Named selections, including the daily RNA build |
| `profiles.yml.example` | Connection template |

## Running it

```bash
cp profiles.yml.example ~/.dbt/profiles.yml
export SNOWFLAKE_ACCOUNT=... SNOWFLAKE_USER=... DBT_DEVELOPER_NAME=felix
dbt deps
dbt build --exclude-resource-type unit_test
dbt test --select test_type:unit
```

Unit tests come second because one of them mocks `this`, which has to exist first. After that, a plain `dbt build` runs both.

The `dev` target writes to schemas prefixed with your name, such as `FELIX_STAGING`, and fails if `DBT_DEVELOPER_NAME` is not set.

To replay a past business date, pin it:

```bash
dbt build --vars '{as_of_date: "2026-11-30"}'
```
