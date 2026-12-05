# Fivetran Source Contracts and dbt Integration

- **Status:** Research note / proposed design
- **Date:** 2026-12-05
- **Scope:** Salesforce, Google Analytics 4, custom banking source
- **CRM decision:** Salesforce selected; HubSpot excluded from the initial scope
- **Research basis:** Fivetran connector documentation, Fivetran Terraform provider documentation, dbt-utils source, Snowflake Dynamic Tables documentation

## 1. Recommendation

Use two documented Fivetran application connectors as concrete source contracts:

1. **Salesforce** for CRM entities and acquisition pipeline.
2. **Google Analytics 4 (GA4)** for digital acquisition and engagement.

Retain a **custom banking ERP schema** as a deliberately designed source contract for accounts, deposit products, balances, and transactions. Do not represent the custom banking schema as a Fivetran-supported connector unless a specific source connector is selected and verified.

This combination gives the project three distinct modeling problems: relational CRM entities, report-oriented analytics data, and a financial operational system with banking-specific keys and measures.

HubSpot is a viable alternative to Salesforce, but the initial implementation should choose one CRM rather than model both without a business requirement. Fivetran publishes a HubSpot ERD and table/field reference as well.

## 2. Connector schema references

### Salesforce

Fivetran documents a one-to-one mapping to Salesforce objects and publishes a schema ERD and table/field reference. Useful objects for this project include:

- `ACCOUNT`
- `CONTACT`
- `LEAD`
- `OPPORTUNITY`
- `CAMPAIGN`
- `CAMPAIGN_MEMBER`
- `OPPORTUNITY_CONTACT_ROLE`

The schema reference documents keys and field types. Salesforce also has native deletion indicators such as `is_deleted`; the connector documentation describes how these interact with Fivetran's soft-delete behavior.

References:
- https://fivetran.com/docs/connectors/applications/salesforce
- https://fivetran.com/docs/connectors/applications/salesforce/connector-schema

### Google Analytics 4

The GA4 connector supports prebuilt reports, custom reports, and metadata reports. Its destination schema is report-oriented rather than a direct copy of a normalized transactional source schema.

Fivetran documents standard fields for prebuilt and custom report tables:

- `date`
- `property`
- `_fivetran_id`

Custom reports add the configured dimensions and metrics. The report definition therefore determines much of the resulting table shape. We should document the selected report configuration as part of the source contract, rather than imply that every GA4 connector produces one universal set of event tables.

References:
- https://fivetran.com/docs/connectors/applications/google-analytics-4
- https://fivetran.com/connectors/google-analytics-4

### HubSpot (alternative CRM)

HubSpot is a reasonable alternative if we prefer a CRM schema with companies, contacts, deals, and association tables. Fivetran publishes its ERD and schema reference. Delete-capture behavior is table- and authorization-dependent, so it should not be assumed uniform across every HubSpot table.

References:
- https://fivetran.com/docs/connectors/applications/hubspot
- https://fivetran.com/docs/connectors/applications/hubspot/connector-schema

## 3. Fivetran Terraform

Fivetran publishes an official Terraform provider. Its documentation covers groups/destinations, connectors, connector schedules, and connector schema configuration.

Relevant resources to evaluate for the repository:

- `fivetran_group`
- `fivetran_destination`
- `fivetran_connector`
- `fivetran_connector_schedule`
- `fivetran_connector_schema_config`

Important operational details:

- A connector resource is created paused; a schedule resource controls whether it runs.
- Connector authorization and setup tests may require interactive or account-specific steps.
- Credentials should be supplied through environment variables or a secrets manager, not committed in Terraform files or tfvars.
- Connector-specific configuration and schema selection need to follow that connector's documented API/provider schema.
- The provider documentation recommends explicit dependency ordering between a destination and its connectors.

For this portfolio, Terraform should define realistic connector resources and schema selections, but use variables and safe defaults so no live connection is created accidentally. We can validate formatting and provider configuration without running `terraform apply`.

References:
- https://fivetran.com/docs/developer-resources/terraform
- https://registry.terraform.io/providers/fivetran/fivetran/latest/docs/resources/connector
- https://registry.terraform.io/providers/fivetran/fivetran/latest/docs/guides/connector_setup
- https://registry.terraform.io/providers/fivetran/fivetran/latest/docs/guides/schema_setup

## 4. Normalize soft-deleted rows in dbt

Fivetran's soft-delete behavior is not identical for every connector or table.

In soft-delete mode, Fivetran commonly adds `_fivetran_deleted` and marks detected deleted rows `TRUE`. However, the ability to detect deletes varies by connector and source API. A column's presence does not prove that every possible source deletion is captured.

Specific cases documented by Fivetran:

- Salesforce uses its `is_deleted` field for deletion detection in soft-delete mode.
- Fivetran's general system-column documentation describes `_fivetran_deleted`, `_fivetran_synced`, and other metadata fields.
- History mode is a different sync mode. It retains record versions and uses `_fivetran_active`, `_fivetran_start`, and `_fivetran_end`; Fivetran drops `_fivetran_deleted` when history mode is enabled.
- Delete indicators should not be treated as reliable during a running re-sync. Fivetran documents temporary inconsistencies during that process.

### Proposed dbt pattern

Preserve the raw replicated relation as-is. Add a reusable macro for the source/staging boundary that generates a consistent active-record predicate based on explicit configuration.

Conceptual interface:

```jinja
{{ fivetran_active_records(
    relation=source('salesforce', 'account'),
    deleted_column='_fivetran_deleted'
) }}
```

For Salesforce objects where the connector exposes `is_deleted`, configure that field instead, or define a source-specific predicate that accounts for the connector's actual destination schema. Do not blindly reference both fields in every relation.

Design requirements:

- Make the deletion column configurable; do not assume every connector has the same metadata.
- Treat NULL as active only when that is the documented and intended source contract.
- Keep the raw source unchanged so downstream models can still inspect tombstones and audit metadata.
- Apply active-row filtering in a consistent staging layer or a clearly named reusable view/macro.
- Document connectors/tables for which delete capture is unsupported or incomplete.
- Do not use this filter in the SCD Type 2 change-capture path when doing so would discard delete events needed to close historical records.
- Define how hard deletes, soft deletes, and Fivetran History mode are handled separately.

The goal is a predictable downstream interface, not a claim that Fivetran provides universal delete capture.

References:
- https://fivetran.com/docs/core-concepts/syncoverview/sync-modes/soft-delete
- https://fivetran.com/docs/core-concepts/syncoverview/system-columns-and-tables
- https://fivetran.com/docs/core-concepts/features
- https://fivetran.com/docs/connectors/applications/salesforce/changelog
- https://fivetran.com/docs/connectors/troubleshooting/system-columns-during-resync

## 5. Explicit column expansion for Dynamic Tables

The macro you described sounds like the dbt-utils `star` macro or a small project-specific wrapper around it.

The dbt-utils implementation calls `get_filtered_columns_in_relation`, which obtains column metadata through the adapter and emits the discovered column names into the compiled SQL. It also supports excluding columns, aliases, prefixes, and suffixes.

Example:

```sql
select
    {{ dbt_utils.star(
        from=ref('stg_salesforce__account'),
        except=['_fivetran_synced', '_fivetran_deleted']
    ) }}
from {{ ref('stg_salesforce__account') }}
```

This is different from sending a literal `SELECT *` through to Snowflake. The generated SQL contains an explicit list of columns when the macro can inspect the relation at execution/compilation time. During dbt parse-only mode, dbt-utils deliberately avoids querying the warehouse, so its macro can return `*` rather than an expanded list. That distinction matters for CI and compile-time behavior.

### Important Snowflake qualification

Current Snowflake documentation says Dynamic Tables using `SELECT *` can automatically adapt to many base-table schema changes, including added and dropped columns. Snowflake also documents cases where `SELECT *` combined with expressions can trigger reinitialization, and cases where explicit column lists are preferable for controlling output columns or excluding sensitive fields.

Therefore, we should not document this as a universal Snowflake rule that Dynamic Tables cannot use `SELECT *`. Instead, capture the observed project requirement as a deliberate SQL-generation convention: Dynamic Table definitions should compile to explicit, deterministic column lists where required by the intended model contract and tested behavior.

Before implementing the wrapper, reproduce the exact failure mode and record:
- dbt and dbt-snowflake versions;
- whether the model is a dbt Dynamic Table materialization or custom materialization;
- whether the source is a table, view, or another Dynamic Table;
- whether the failure occurs during parse, compile, create, or refresh;
- the generated SQL and Snowflake error.

Also account for schema discovery: relation-introspection macros need an existing relation and suitable warehouse permissions. They may not be usable for a brand-new or unavailable relation in parse-only CI. We should make the macro behavior explicit for those contexts rather than silently emitting `SELECT *`.

References:
- https://github.com/dbt-labs/dbt-utils/blob/main/macros/sql/star.sql
- https://github.com/dbt-labs/dbt-utils/blob/main/macros/sql/get_filtered_columns_in_relation.sql
- https://docs.snowflake.com/en/user-guide/dynamic-tables/modify
- https://docs.snowflake.com/en/user-guide/dynamic-tables/troubleshoot-refreshes

## 6. Proposed source layout

The dbt source declarations should reflect connector-specific destination schemas. The names below are illustrative and should be aligned with Terraform's `destination_schema.name` values:

```text
models/
  source/
    salesforce/
      _salesforce__sources.yml
      stg_salesforce__account.sql
      stg_salesforce__contact.sql
      stg_salesforce__lead.sql
      stg_salesforce__opportunity.sql
    google_analytics_4/
      _google_analytics_4__sources.yml
      stg_ga4__traffic_acquisition.sql
      stg_ga4__landing_page.sql
    banking_erp/
      _banking_erp__sources.yml
      stg_banking_erp__account.sql
      stg_banking_erp__deposit_account.sql
      stg_banking_erp__deposit_transaction.sql
```

The GA4 model names are examples only; their actual source tables depend on the configured prebuilt/custom reports. The banking ERP schema is our own documented contract.

## 7. Open implementation decisions

1. Confirm Salesforce + GA4 as the two initial Fivetran application connectors.
2. Confirm whether the CRM should instead be HubSpot.
3. Select the GA4 report(s), dimensions, and metrics so its schema is deterministic.
4. Define the banking ERP source contract and business keys.
5. Decide whether active-row normalization is implemented as a macro that generates predicates, a project-specific staging convention, or both.
6. Reproduce the Dynamic Table `SELECT *` issue and confirm whether `dbt_utils.star` is the correct fix for the exact materialization/version combination.
7. Pin provider and package versions before writing Terraform and dbt code.

## Sources

All references below are official product documentation or project source:

- Fivetran Salesforce connector: https://fivetran.com/docs/connectors/applications/salesforce
- Fivetran Salesforce schema: https://fivetran.com/docs/connectors/applications/salesforce/connector-schema
- Fivetran GA4 connector: https://fivetran.com/docs/connectors/applications/google-analytics-4
- Fivetran HubSpot connector: https://fivetran.com/docs/connectors/applications/hubspot
- Fivetran soft delete mode: https://fivetran.com/docs/core-concepts/syncoverview/sync-modes/soft-delete
- Fivetran system columns: https://fivetran.com/docs/core-concepts/syncoverview/system-columns-and-tables
- Fivetran Terraform provider: https://fivetran.com/docs/developer-resources/terraform
- Fivetran Terraform connector resource: https://registry.terraform.io/providers/fivetran/fivetran/latest/docs/resources/connector
- dbt-utils star macro: https://github.com/dbt-labs/dbt-utils/blob/main/macros/sql/star.sql
- Snowflake Dynamic Tables schema evolution: https://docs.snowflake.com/en/user-guide/dynamic-tables/modify


## 8. Platform and infrastructure decisions

Salesforce is the selected CRM connector for the initial implementation. HubSpot is retained only as a documented alternative, not as an active source in the initial project scope.

The project is Snowflake-first. Source models, macros, and materializations may use Snowflake-native SQL and features directly. We are not targeting ANSI portability or another warehouse. Do not add compatibility abstractions without a concrete need.

Terraform will have one root-level directory with platform-specific areas:

```text
terraform/
  snowflake/
  fivetran/
  dbt/
```

The detailed rationale and trade-offs are recorded in ADR-002:
`docs/decisions/ADR-002-snowflake-first-platform-and-terraform-layout.md`.
