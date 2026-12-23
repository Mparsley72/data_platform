# ADR-002: Snowflake-First Platform and Infrastructure Layout

- **Status:** Accepted
- **Date:** 2026-12-05
- **Decision owners:** Repository maintainers
- **Related areas:** SQL conventions, dbt, Snowflake, Terraform, Fivetran

## Context

The project needs an explicit technical point of view. It is not intended to be a warehouse-agnostic dbt demonstration or a portability exercise. The target platform is Snowflake, and the implementation should use Snowflake's capabilities deliberately where they improve clarity, maintainability, or operational behavior.

The repository will illustrate several infrastructure concerns together: Snowflake resources, Fivetran connectors, and dbt Cloud configuration. These examples are permanently non-deployable and do not describe connected services.

## Decisions

### 1. Snowflake is the primary and only target warehouse

The project is Snowflake-first. Model SQL, macros, materializations, tests, and operational patterns will be designed for Snowflake.

We will not adopt an ANSI-SQL-first or lowest-common-denominator SQL policy for the sake of hypothetical cross-warehouse portability. Snowflake-native functions and syntax are acceptable when they make the implementation clearer or more maintainable.

Examples may include Snowflake-specific date/time operations, semi-structured data handling, safe casting, hashing, windowing, and Dynamic Table capabilities. Use the most appropriate Snowflake feature rather than wrapping every native capability in an abstraction solely to imitate generic SQL.

### 2. No artificial anti-Snowflake abstraction layer

We will not introduce portability macros, adapter dispatch layers, or compatibility branches without a concrete requirement. Avoiding Snowflake-native functionality creates unnecessary complexity and can make SQL less readable.

The intended standard is:

- Prefer clear, idiomatic Snowflake SQL.
- Use dbt abstractions where they provide real project-level value, such as materializations, reusable predicates, and environment-aware configuration.
- Keep warehouse-specific behavior explicit rather than disguising it as generic SQL.
- Document meaningful Snowflake-specific assumptions at the relevant macro or model boundary.
- Do not claim cross-warehouse compatibility.

### 3. Portability is not a design constraint

The project does not need to run unchanged on another data warehouse. If a future migration is required, SQL and configuration can be assessed and translated as a deliberate migration effort using appropriate tooling and engineering review.

AI-assisted translation and automated conversion tools may accelerate that work, but they do not guarantee semantic equivalence. Differences in data types, null handling, timestamp semantics, incremental behavior, transaction behavior, and platform-specific features still require validation.

Accordingly, hypothetical future portability is not a reason to compromise the Snowflake implementation today.

### 4. Terraform repository layout

Keep one high-level `terraform/` directory at the repository root, with separate subdirectories for each managed platform:

```text
terraform/
  snowflake/
    modules/
    environments/
    ...
  fivetran/
    modules/
    environments/
    ...
  dbt_cloud/
    modules/
    environments/
    ...
```

The three areas have distinct responsibilities:

- `snowflake/`: databases, schemas, roles, grants, warehouses, and other Snowflake resources in project scope.
- `fivetran/`: destinations, connectors, connector schedules, and schema configuration.
- `dbt_cloud/`: conceptual dbt Cloud project, repository, connection, and development-environment resources.

Each area should have clear provider/version requirements, inputs, outputs, and environment boundaries. Shared root-level documentation may explain how the Terraform areas fit together. Avoid a single monolithic root module that couples unrelated provider resources.

Terraform is never to be applied. The examples use placeholder values and are for architecture review only.

### 5. Salesforce is the selected CRM source

Use the Fivetran Salesforce connector as the CRM source contract. HubSpot is not part of the initial connector scope.

Salesforce provides a useful relational source model for demonstrating accounts, contacts, leads, opportunities, campaigns, and their relationships. The dbt source declarations and staging models must follow the selected Fivetran connector schema and configured destination schema, rather than assuming every optional Salesforce object or field is enabled.

RNA is the selected banking source and is assumed to arrive through Fivetran's SQL Server connector.

## Consequences

### Positive

- SQL and macros can use Snowflake features directly and remain easier to read.
- The repository has a clear platform identity and avoids unsupported claims of warehouse portability.
- Terraform ownership is easy to navigate while keeping provider concerns separated.
- Salesforce is a concrete, documented CRM contract rather than an invented source schema.

### Trade-offs

- Models and macros are intentionally Snowflake-specific.
- A future warehouse migration would require a planned translation and validation effort.
- Provider versions and resource schemas must be managed separately for Snowflake, Fivetran, and dbt Cloud.
- Salesforce connector configuration determines which documented objects and fields are actually available.

## Review questions

1. Confirm the Snowflake-first SQL policy and the decision not to target ANSI portability.
2. Confirm the three Terraform subdirectories: `snowflake/`, `fivetran/`, and `dbt_cloud/`.
3. Confirm Salesforce as the sole CRM connector for the initial scope.


## Current repository placement amendment (2026-12-07)

The repository root is the platform boundary. The dbt project is located in `analytics/`; Terraform remains a peer directory. The Terraform platform directories are `snowflake/`, `fivetran/`, and `dbt_cloud/`. This supersedes any earlier `terraform/dbt/` naming.


## Implementation (2026-12-23)

- `snowflake/` has modules for databases, warehouses, roles, and service users. Each is used several times, and the role module keeps all of a role's grants in one place. The other two roots have nothing to reuse, so they have no modules.
- Inventory lives in YAML under each root's `config/`, and the `.tf` files hold only the logic. Most changes add or adjust a job, role, or table, so the diff shows that and nothing else, and the author does not need to know HCL. The cost is that YAML has no types: preconditions and `terraform test` catch the mistakes that matter.
- Environments are entries in that YAML instead of `environments/` directories. The four databases share an account and differ in a handful of values, which are easier to compare side by side. Separate accounts would need separate roots and state.
- Service users authenticate with key pairs. Snowflake is retiring password sign-in for service users.
- Salesforce source columns use the connector's snake_case names, such as `close_date` and `is_deleted`.
