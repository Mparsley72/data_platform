# Snowflake

| Path | Contents |
|---|---|
| `config/databases.yml` | `ANALYTICS_DEV`, `_UAT`, `_TEST`, `_PROD`, plus `RAW` and `GOVERNANCE` |
| `config/warehouses.yml` | Warehouses (ADR-004) |
| `config/roles.yml` | Every role and what it can reach |
| `config/service_users.yml` | Key-pair users for dbt Cloud and Fivetran |
| `config/raw_tables.yml` | Change tracking and PII tags on tables Fivetran creates |
| `governance.tf` | PII tag and masking policy (ADR-009) |
| `monitoring.tf` | Alert on failed Dynamic Table refreshes (ADR-010) |
| `tests/` | Access rules, checked against a mocked provider |

The other `.tf` files turn the YAML with the same name into module calls.

## Modules

| Module | Creates |
|---|---|
| `database` | A database and its schemas |
| `warehouse` | A warehouse with the project's suspend, timeout, and size rules |
| `role` | An account role and its privileges |
| `service_user` | A key-pair user, its role, and its network policy |

## Access model

People receive job roles. Job roles inherit access roles.

| Role | Kind | Reads | Writes | PII |
|---|---|---|---|---|
| `ANALYST` | Job | Production marts and integrations | Nothing | Masked |
| `DATA_ENGINEER` | Job | Production marts and integrations, `RAW` | `ANALYTICS_DEV` | Masked |
| `ANALYTICS_DBT_DEV`, `_UAT`, `_TEST` | Access | `RAW` | Own database | Masked |
| `ANALYTICS_DBT_PROD` | Access | `RAW` | `ANALYTICS_PROD` | Clear |
| `ANALYTICS_PROD_READER` | Access | Production marts and integrations | Nothing | Masked |
| `ANALYTICS_PII_READER` | Access | Nothing by itself | Nothing | Clear |
| `FIVETRAN_INGEST_ROLE` | Access | `RAW` | `RAW` | Clear |

The production dbt role cannot create schemas. A new layer is a reviewed change to `databases.yml`.

### Adding a role

Add an entry to `config/roles.yml` and give each schema an access level: `use`, `read`, `build`, or `ingest`. `DATABASE.*` covers every schema that `databases.yml` lists for that database. Set `pii: clear` only for a role that needs unmasked values.

## First deployment

1. Copy `terraform.tfvars.example` to `terraform.tfvars`, fill it in, and apply.
2. Run the first Fivetran sync, which creates the raw tables.
3. Apply again with `raw_tables_loaded = true`, using a role that can alter Fivetran's tables. This turns on change tracking and tags PII.
4. Run dbt. The Salesforce Dynamic Tables depend on step 3.

Until step 3, the dbt roles can read clear PII in `RAW`. Grant `DATA_ENGINEER` to people only afterwards.
