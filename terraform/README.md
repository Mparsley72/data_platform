# Terraform

Three root modules, one per platform, so a change to a connector never plans against warehouse grants.

| Root | Owns |
|---|---|
| [`snowflake/`](snowflake/README.md) | Databases, schemas, warehouses, roles, grants, masking, service users |
| [`fivetran/`](fivetran/README.md) | Destination, connectors, table selection, schedules |
| [`dbt_cloud/`](dbt_cloud/README.md) | Project, environments, credentials, jobs |

## YAML says what, Terraform says how

Each root reads its inventory from `config/*.yml`. The `.tf` files hold the logic that turns it into resources.

| To change | Edit |
|---|---|
| A job's schedule, steps, or trigger | `dbt_cloud/config/jobs.yml` |
| Environments and their variables | `dbt_cloud/config/environments.yml` |
| Databases and schemas | `snowflake/config/databases.yml` |
| Warehouses | `snowflake/config/warehouses.yml` |
| What a role can reach | `snowflake/config/roles.yml` |
| Service users | `snowflake/config/service_users.yml` |
| Change tracking and PII on raw tables | `snowflake/config/raw_tables.yml` |
| Replicated tables, blocked columns, sync frequency | `fivetran/config/connectors.yml` |

Secrets and values that differ per account are Terraform variables, never YAML.

## Working with the roots

Apply them in this order: Fivetran and dbt Cloud sign in as service users that the Snowflake root creates: Snowflake, Fivetran, dbt Cloud. They share object names by convention rather than remote state, so each root can be planned alone.

The tests plan the real YAML against mocked providers, so they need no account. They check rules that `validate` cannot, such as production dbt never holding `CREATE SCHEMA`.

No backend is configured. A real deployment needs a remote backend with locking and one state per root.

```bash
terraform -chdir=snowflake init -backend=false
terraform -chdir=snowflake validate
terraform -chdir=snowflake test
```
