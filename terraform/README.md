# Terraform

Three root modules, one per platform, so a change to a connector never plans against warehouse grants.

| Root | Owns |
|---|---|
| [`snowflake/`](snowflake/README.md) | Databases, schemas, warehouses, roles, grants, masking, service users |
| [`fivetran/`](fivetran/README.md) | Destination, connectors, table selection, schedules |
| [`dbt_cloud/`](dbt_cloud/README.md) | Project, environments, credentials, jobs |

Apply them in that order: Fivetran and dbt Cloud sign in as service users that the Snowflake root creates. They share object names by convention rather than remote state, so each root can be planned alone.

No backend is configured. A real deployment needs a remote backend with locking and one state per root.

```bash
terraform -chdir=snowflake init -backend=false
terraform -chdir=snowflake validate
```
