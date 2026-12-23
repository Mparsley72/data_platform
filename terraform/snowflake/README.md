# Snowflake

| File | Contents |
|---|---|
| `environments.tf` | Dev, test, CI, and production, each an instance of `modules/dbt_environment` |
| `raw.tf` | Landing database and the Fivetran role |
| `warehouses.tf` | Warehouses and the monthly credit limit (ADR-004) |
| `governance.tf` | PII tag, masking policy, and who sees clear values (ADR-009) |
| `readers.tf` | Read-only access to production marts and integrations |
| `service_users.tf` | Key-pair users for dbt Cloud and Fivetran |

## Access model

| Role | Reads | Writes | PII |
|---|---|---|---|
| `ANALYTICS_DBT_DEV`, `_TEST`, `_CI` | `RAW` | Own database | Masked |
| `ANALYTICS_DBT_PROD` | `RAW` | `ANALYTICS_PROD` | Clear |
| `ANALYTICS_PROD_READER` | Production marts and integrations | Nothing | Masked |
| `ANALYTICS_PII_READER` | Nothing by itself; combine with another role | Nothing | Clear |
| `FIVETRAN_INGEST_ROLE` | `RAW` | `RAW` | Clear |

The production dbt role cannot create schemas. A new layer is a reviewed Terraform change.

## First deployment

PII columns in `RAW` can be tagged only after Fivetran creates the tables. Apply once, run the first sync, then apply again with `raw_tables_loaded = true`. Until that second apply, the development, test, and CI roles can read clear values in `RAW`, so grant those roles to people only afterwards.
