# Data Platform

A Snowflake-first analytics engineering platform built around dbt, Terraform, and Fivetran.

This repository is an engineering implementation and reference. It must distinguish source contracts, executable configuration, and verified runtime behavior. Do not describe infrastructure as deployed or pipelines as running unless those outcomes have been observed.

## Repository layout

- `analytics/`: the dbt project. All dbt project code and configuration belongs here.
- `terraform/`: infrastructure definitions, separated by platform.
- `docs/`: architecture decisions, design notes, and operational guidance.
- `scripts/`: repository-level engineering utilities.
- `.github/workflows/`: pull-request and CI automation.

## Platform decisions

- Snowflake is the target warehouse; use idiomatic Snowflake SQL.
- dbt owns transformation orchestration, dependency management, and model organization.
- Fivetran owns supported source replication.
- Terraform describes Snowflake, Fivetran, and dbt Cloud infrastructure independently.
- Model layers are staging, intermediate, curated, and marts.
- Curated is the normal foundation for marts. A direct intermediate-to-marts dependency is an allowed, documented exception when it is the most practical way to deliver value.
- Model properties live in one YAML file per model.
- Keep tests focused on meaningful data contracts, especially key uniqueness and nullability.
- Feature branches use `feature/<short-description>`; changes flow through `stage` before `main`.

## Current implementation status

The repository foundation and architecture documentation are being established. Terraform resources are not applied, no Snowflake account is provisioned, and no Fivetran connector is syncing data yet. Credentials and environment-specific identifiers must be supplied outside the repository.

See [Repository Structure](docs/architecture/repository-structure.md) and the [Architecture Decision Records](docs/decisions/).
