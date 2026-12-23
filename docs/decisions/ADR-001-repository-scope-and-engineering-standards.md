# ADR-001: Repository Scope and Engineering Standards

- **Status:** Accepted
- **Date:** 2026-12-05
- **Decision owners:** Repository maintainers
- **Related areas:** dbt, Snowflake, Terraform, GitHub Actions, SQLFluff

## Context

This repository is a conceptual portfolio example of how a maintainable analytics engineering platform could be designed. It is never intended to be deployed. Terraform, dbt, connector, and CI files are review artifacts only; no real infrastructure, integrations, credentials, data, or executed pipelines are part of this project.

The repository should make the engineering decisions inspectable: a reviewer should be able to follow the project structure, configuration, SQL, macros, infrastructure definitions, and CI workflows without needing access to a Snowflake account or dbt Cloud environment.

The implementation should be technically credible and internally consistent. It should not imply that data has been ingested, infrastructure has been provisioned, or pipelines have executed when those activities have not occurred.

## Decision

### 1. Repository organization

Keep the dbt project and Terraform configuration as peer projects in one repository. Keep CI workflows and supporting documentation alongside them.

The dbt project will use four transformation layers and a separate outbound integration layer:

- `staging`: source-aligned models over replicated relations; dbt source declarations document upstream contracts.
- `intermediate`: reusable transformations and business logic.
- `curated`: conformed dimensions, facts, and intentional OBTs.
- `marts`: business-domain analytical products.
- `integrations`: destination-specific outbound contracts, with delivery handled outside dbt.

The current reference domain connects banking customers represented in RNA with sales activity represented in Salesforce. RNA is assumed to arrive through a SQL Server source connection; source schema and table details remain illustrative until verified.

dbt models and source declarations will not pretend to perform ingestion. Fivetran owns inbound replication; dbt source declarations communicate expected interfaces and dependencies without requiring populated relations. Fivetran-landing relations live in the raw database, separate from dbt model schemas.

### 2. Snowflake environment model

Terraform will describe four separate databases:

| Database | Intended use |
|---|---|
| `ANALYTICS_DEV` | Developer and development workloads |
| `ANALYTICS_TEST` | Integration and functional testing |
| `ANALYTICS_CI` | Isolated pull-request validation |
| `ANALYTICS_PROD` | Production workloads |

Replicated source relations are represented in the separate `RAW` database, in `RNA_DBO` and `SALESFORCE` schemas. The shared dbt layer schemas are `STAGING`, `INTERMEDIATE`, `CURATED`, `MARTS`, and `INTEGRATIONS`; `DBT_DEFAULT` is the default for seeds and snapshots. In `ANALYTICS_DEV`, `generate_schema_name` prefixes those base names with `DBT_DEVELOPER_NAME` (for example, `FELIX_STAGING`) to isolate developer workspaces. `ANALYTICS_TEST`, `ANALYTICS_CI`, and `ANALYTICS_PROD` use the shared schema names.

Terraform will also illustrate a small role-based access model and grants that express separation between development, CI, and production-named example environments. These environment names do not represent real accounts. The files contain placeholders only and must never be given credentials or applied.

Terraform definitions are illustrative and reviewable. They must never be applied to any account; creating live services is permanently outside this project's scope.

### 3. dbt engineering patterns

The dbt project will demonstrate:

- Incremental models, including unique keys, incremental predicates or filters where appropriate, and documented full-refresh behavior.
- dbt snapshots that capture SCD Type 2 history from current-state RNA staging relations.
- The Snowflake Labs `dbt_semantic_view` package for managing Snowflake Semantic Views.
- Environment-aware schema naming.
- A Dynamic Table abstraction that distinguishes production refresh behavior from lower-environment cost controls.
- Generic and singular tests, model contracts or source documentation where appropriate.

#### Reusable macros and materializations

The macro examples address recurring platform-specific needs, not provide abstractions for their own sake:

- `fivetran_is_deleted` normalizes Fivetran's deletion marker while staging preserves the separate source-system deletion indicator.
- `dbt_utils.star` covers column selection with exclusions. The project does not maintain its own version.
- The RNA PERSON and ORG snapshots use dbt's snapshot materialization with explicit unique keys and tracked columns. `current_record` filters snapshot history to the row whose `dbt_valid_to` is null.
- `configure_dynamic_table` configures dbt-snowflake's native Dynamic Table materialization. `generate_schema_name` prefixes the `dev` target's layer schemas with the developer name to isolate workspaces; `test`, `ci`, and `prod` use the shared layer schema names.
- Semantic Views use the version-pinned Snowflake Labs package materialization, not a project-authored custom materialization.

The RNA snapshots observe current-state staging relations and keep history for changes detected at snapshot execution. Their check columns intentionally exclude Fivetran's sync timestamp. A snapshot cannot reveal intermediate changes between observations. `hard_deletes='invalidate'` expires the prior version when a key disappears; it does not invent a source deletion event. The current customer reference filters to each snapshot's open row and then applies the source and Fivetran deletion flags.

The semantic-view example delegates DDL lifecycle behavior to the pinned package. No generated DDL, grants, dependencies, or runtime behavior have been verified against a live account.

The Dynamic Table example shows different refresh settings for development-named and production-named targets. These are design examples only; no account behavior or freshness has been verified.

### 4. Configuration

Keep project configuration, runtime variables, and selection logic distinct.

- `dbt_project.yml` will contain project configuration and stable defaults.
- `selectors.yml` will define named model-selection groups for common developer and CI workflows.
- `vars.yml` holds runtime values. dbt loads it automatically from version 1.12, which `require-dbt-version` enforces. dbt rejects a project that defines `vars` in both files, so `dbt_project.yml` defines none.

Environment-specific values and credentials must not be embedded in model SQL.

### 5. CI and validation

GitHub Actions will provide repeatable pull-request checks. The intended checks include:

1. SQLFluff linting using the Snowflake dialect and the Jinja templater. The dbt templater needs a live connection, which pull-request checks on GitHub do not have.
2. dbt parsing, which needs no connection.
3. YAML and project-configuration validation.
4. Terraform formatting and validation.
5. A state-aware dbt validation workflow using a prior manifest, modified-model selection, downstream selection, deferral, and empty builds where supported.

The intended state-based pattern is conceptually:

```bash
dbt build \
  --select state:modified+ \
  --state ./artifacts/production \
  --defer \
  --empty
```

The conceptual dbt Cloud PR job targets `ANALYTICS_TEST` and writes to dbt Cloud's isolated `dbt_cloud_pr_` schema. It defers to the Production environment for state comparison. The separate `ci` profile output remains an isolated target for any account-backed validation design outside dbt Cloud. No job has run.

Incremental models and Dynamic Tables require special attention in empty CI builds. If a model type cannot use the standard empty-build path, a separate CI execution strategy must create a zero-row relation without changing its production behavior. A full refresh by itself is not proof that the resulting relation is empty; the generated SQL and resulting behavior must be validated.

CI workflows are source artifacts in this repository. Unless a workflow is actually run and its result is observed, documentation must not claim that it passed.

### 6. Terraform scope

Terraform examples sit alongside dbt and describe four conceptual databases, selected roles, grants, and environment-specific configuration. They are permanently non-deployable portfolio material.

A dbt Cloud provider example describes a project, repository link, Test and Production environments, a PR CI job for PRs into `stage`, and a production CD job on merges into `main`. It does not represent a configured dbt Cloud account and must never be applied.

### 7. Git workflow

Use the following branch conventions:

- `main`: reviewed reference-example baseline.
- `stage`: integration branch for changes intended to be reviewed together.
- `feature/<short-description>`: short-lived development branches.

Feature branches should be reviewed through pull requests into `stage`. Changes should be promoted from `stage` to `main` after validation and review. Work should not be committed directly to `main`.

### 8. Documentation and code quality

Documentation should read like an internal engineering design: concise, specific, and explicit about assumptions and trade-offs.

Prefer:

- Clear names over clever abstractions.
- Small, cohesive modules over broad frameworks.
- Comments that explain non-obvious behavior or constraints.
- Explicit configuration and documented defaults.
- Architecture decision records for decisions with meaningful consequences.
- Verified examples over claims of execution.

Avoid promotional language, decorative badges, unsupported performance claims, fabricated run output, and generic statements that do not help a reviewer understand the implementation.

## Consequences

### Positive

- The repository can be reviewed without access to external infrastructure.
- Infrastructure, transformation logic, and CI design are represented together.
- Environment boundaries and operational assumptions are visible in code.
- Advanced patterns are documented with their constraints rather than presented as magic abstractions.

### Trade-offs

- Some behavior cannot be fully demonstrated without a Snowflake account or dbt Cloud environment.
- Custom materializations and adapter-specific behavior require careful version compatibility testing.
- State-aware CI requires a trustworthy prior manifest and a deliberate artifact strategy.
- Snapshot history reflects only states observed by dbt runs; change events between runs are not recoverable.

## Out of scope

- Loading or fabricating banking data.
- Applying Terraform to a real account.
- Connecting to production Snowflake or dbt Cloud.
- Claiming successful pipeline runs that have not occurred.
- Building a functioning dashboard that depends on a live backend.

## Review questions

This ADR records a conceptual reference design, not a deployment proposal. Review questions are for assessing the example:

1. The four-database model and shared logical schemas.
2. The `main` / `stage` / `feature/<short-description>` promotion flow.
3. The boundary between source contracts and actual ingestion.
4. Whether the RNA snapshot check columns and observed-change limitations are clear.
5. The desired Dynamic Table behavior in development, test, and CI.
6. Whether the illustrated dbt Cloud resources communicate the intended project setup clearly.


## Current agreed amendments (2026-12-07)

The following agreements supersede conflicting earlier wording in this proposed ADR:

- The dbt project lives entirely in the repository-root `analytics/` directory.
- The dbt model layers are `staging/`, `intermediate/`, `curated/`, and `marts/`.
- Staging and source-specific intermediate models are grouped by source system. Cross-system intermediate work may use an appropriate business-domain grouping.
- Curated contains only `dimensions/`, `facts/`, and `obt/`.
- Marts are grouped by consuming business domain (for example deposits, lending, customer, and finance).
- Marts should normally depend on curated models. A direct intermediate-to-marts dependency is permitted when it is the practical choice; document the rationale. Do not create a pointless curated pass-through solely to satisfy a diagram.
- Terraform is a peer project under repository-root `terraform/`, separated into `dbt_cloud/`, `snowflake/`, and `fivetran/`.
- Feature branches use `feature/<short-description>`, and the promotion path is feature branch → `stage` → `main`.
- Salesforce is the selected CRM source, and RNA is the selected banking source, assumed to arrive through Fivetran's SQL Server connector.

These amendments are the current working standard for the conceptual example. They do not authorize deployment.


## Implementation (2026-12-23)

| Commitment | Where |
|---|---|
| Incremental models | `tr_account_calculate_daily_balances`, `fct_account_transactions`, `fct_loan_daily_positions`; ADR-007 |
| Snapshots | `analytics/snapshots/` |
| Semantic Views | `semantic_crm_opportunity_pipeline`, `semantic_deposits_daily_balances` |
| Dynamic Tables | Salesforce facts, dimensions, and marts; ADR-010 |
| Model contracts | `fct_account_transactions`, `mart_customer_relationship_summary` |
| Credential-free CI | `.github/workflows/ci.yml` |
| State-aware CI | `terraform/dbt_cloud/config/jobs.yml`; ADR-008 |

The banking domain now covers accounts, transactions, and loans. The original scope stopped at customers.

`ANALYTICS_UAT` replaces `ANALYTICS_CI` for pull-request validation. ADR-010 has the current environment list.
