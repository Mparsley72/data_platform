# Data Platform

A Snowflake-first analytics engineering platform built around dbt, Terraform, and Fivetran.

This repository is an engineering reference implementation. Files should be clean, internally consistent, and as close to executable as practical. Clearly distinguish documented assumptions from verified runtime behavior. Do not describe infrastructure as deployed or pipelines as running unless those outcomes have been observed.

## Repository layout

- `analytics/`: the dbt project, including model SQL, source contracts, tests, and local profile example.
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

## Reference implementation

The first end-to-end example is a Salesforce CRM pipeline covering Account, Contact, and Opportunity source contracts, staging models, an intermediate enrichment, a curated account dimension and opportunity fact, and a currency-aware opportunity pipeline mart. See [Salesforce example pipeline](docs/architecture/salesforce-example-pipeline.md).

These source definitions are explicit assumptions for an example, not claims about an existing Salesforce org or Fivetran connector.

## Runtime status

No Snowflake resources have been provisioned or applied, no Fivetran connector is configured or syncing, and no dbt Cloud project or job is deployed. The Terraform and dbt artifacts are maintained as a reference architecture and can be validated locally without live service connections.

See [Repository Structure](docs/architecture/repository-structure.md) and the [Architecture Decision Records](docs/decisions/).
