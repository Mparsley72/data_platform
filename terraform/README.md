# Terraform

Terraform is maintained as a separate repository-level project from the dbt project. Each platform directory owns its provider configuration, state boundary, environment roots, and modules.

- `snowflake/`: databases, schemas, warehouses, roles, grants.
- `fivetran/`: destination, connectors, schedules, connector schema configuration.
- `dbt_cloud/`: dbt Cloud project, environments, jobs, and connection configuration.

Use separate environment roots and state for independently deployable platform/environment combinations. Modules should represent real reusable responsibilities, not exist merely to populate a conventional tree. No credentials or Terraform state files belong in Git. Do not run `apply` against a real account without an explicit deployment plan and approval.