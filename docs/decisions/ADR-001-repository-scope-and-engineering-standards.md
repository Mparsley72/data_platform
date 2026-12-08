# ADR-001: Repository Scope and Engineering Standards

- **Status:** Proposed
- **Date:** 2026-12-05
- **Decision owners:** Repository maintainers
- **Related areas:** dbt, Snowflake, Terraform, GitHub Actions, SQLFluff

## Context

This repository is intended to demonstrate how a maintainable analytics engineering platform can be designed and implemented. It is a code-review and portfolio artifact, not a live data platform.

The repository should make the engineering decisions inspectable: a reviewer should be able to follow the project structure, configuration, SQL, macros, infrastructure definitions, and CI workflows without needing access to a Snowflake account or dbt Cloud environment.

The implementation should be technically credible and internally consistent. It should not imply that data has been ingested, infrastructure has been provisioned, or pipelines have executed when those activities have not occurred.

## Decision

### 1. Repository organization

Keep the dbt project and Terraform configuration as peer projects in one repository. Keep CI workflows and supporting documentation alongside them.

The dbt project will use three model layers:

- `source`: thin representations of upstream source relations and their contracts.
- `intermediate`: reusable transformations and business logic.
- `curated`: business-facing dimensions, facts, and reporting models.

The initial business domain will be banking, with illustrative upstream systems for a banking ERP, an application platform, and Google Analytics. The reporting example will focus on deposit balances and deposit growth.

The source layer will not pretend to perform ingestion. Model SQL and source declarations will communicate expected interfaces and dependencies without requiring populated relations.

### 2. Snowflake environment model

Terraform will describe four separate databases:

| Database | Intended use |
|---|---|
| `ANALYTICS_DEV` | Developer and development workloads |
| `ANALYTICS_TEST` | Integration and functional testing |
| `ANALYTICS_CI` | Isolated pull-request validation |
| `ANALYTICS_PROD` | Production workloads |

The logical model-layer schemas will be consistent across environments: `SOURCE`, `INTERMEDIATE`, and `CURATED`.

Terraform will also demonstrate a small role-based access model and grants that express separation between development, CI, and production. Credentials and account-specific values must be supplied externally; secrets must not be committed.

Terraform code should be valid and reviewable, but applying it to an actual Snowflake account is outside the project scope.

### 3. dbt engineering patterns

The dbt project will demonstrate:

- Incremental models, including unique keys, incremental predicates or filters where appropriate, and documented full-refresh behavior.
- A reusable SCD Type 2 framework for creating and maintaining history across source tables.
- A custom materialization for managing Snowflake semantic views.
- Environment-aware schema naming.
- A Dynamic Table abstraction that distinguishes production refresh behavior from lower-environment cost controls.
- Generic and singular tests, model contracts or source documentation where appropriate.

The SCD Type 2 design must distinguish the initial full restore from subsequent change capture. A full snapshot cannot reveal intermediate changes that occurred between snapshots. The implementation must therefore define the expected change input, business key, change-detection strategy, effective dating, current-row handling, and deletion semantics. Deletions will only be represented when the upstream feed provides sufficient evidence.

The semantic-view implementation should use dbt's materialization lifecycle rather than presenting arbitrary DDL execution as a complete materialization. Exact Snowflake DDL, replacement behavior, grants, dependencies, and adapter compatibility will be validated during implementation.

Dynamic Table behavior must be explicit by environment. Lower environments should avoid unnecessary automatic refresh work where supported, while production retains its intended freshness policy. Any manual refresh or suspension/resumption workflow must be verified against Snowflake's supported commands and the selected dbt integration before it is documented as implemented.

### 4. Configuration

Keep project configuration, runtime variables, and selection logic distinct.

- `dbt_project.yml` will contain project configuration and stable defaults.
- `selectors.yml` will define named model-selection groups for common developer and CI workflows.
- `vars.yml` will be a repository-managed source of runtime values, loaded explicitly by the relevant command or wrapper.

dbt does not automatically load an arbitrary `vars.yml` file. The implementation must provide and document the mechanism that passes those values to dbt, rather than implying automatic discovery.

Environment-specific values and credentials must not be embedded in model SQL.

### 5. CI and validation

GitHub Actions will provide repeatable pull-request checks. The intended checks include:

1. SQLFluff linting using the Snowflake dialect and dbt templater.
2. dbt parsing and compilation checks that do not require production data.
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

The exact command, state-artifact source, target configuration, and selector behavior will be validated against the chosen dbt version and CI design. CI must target `ANALYTICS_CI`, not development or production.

Incremental models and Dynamic Tables require special attention in empty CI builds. If a model type cannot use the standard empty-build path, a separate CI execution strategy must create a zero-row relation without changing its production behavior. A full refresh by itself is not proof that the resulting relation is empty; the generated SQL and resulting behavior must be validated.

CI workflows are source artifacts in this repository. Unless a workflow is actually run and its result is observed, documentation must not claim that it passed.

### 6. Terraform scope

Terraform will be maintained alongside dbt and will demonstrate reusable definitions for the four databases, selected roles, grants, and environment-specific configuration.

A dbt Cloud provider integration may be added to describe projects, environments, and jobs. It should only be included when the resource definitions and provider version can be validated. No real infrastructure deployment is required for this project.

### 7. Git workflow

Use the following branch conventions:

- `main`: reviewed, production-quality baseline.
- `stage`: integration branch for changes intended to be reviewed together.
- `feature_*`: short-lived development branches.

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
- The SCD Type 2 framework must define source change semantics before it can be safely generalized.

## Out of scope

- Loading or fabricating banking data.
- Applying Terraform to a real account.
- Connecting to production Snowflake or dbt Cloud.
- Claiming successful pipeline runs that have not occurred.
- Building a functioning dashboard that depends on a live backend.

## Review questions

This ADR is proposed for review. Before treating it as accepted, confirm:

1. The four-database model and shared logical schemas.
2. The `main` / `stage` / `feature_*` promotion flow.
3. The boundary between source contracts and actual ingestion.
4. The intended SCD Type 2 change-feed contract.
5. The desired Dynamic Table behavior in development, test, and CI.
6. Whether dbt Cloud Terraform resources belong in the initial scope or a later increment.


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
- Salesforce is the selected CRM source, alongside Google Analytics 4 and a separately documented custom banking source contract.

These amendments are the current working standard. This ADR remains proposed until reviewed.
