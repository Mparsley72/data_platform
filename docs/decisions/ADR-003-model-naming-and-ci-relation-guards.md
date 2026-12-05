# ADR-003: Model Naming Conventions and SQL Relation Reference Checks

- **Status:** Proposed
- **Date:** 2026-12-05
- **Related areas:** dbt model organization, SQL conventions, CI validation

## Context

The project needs model names that communicate the role of a relation without requiring the reader to open the SQL. The naming system distinguishes dimensional and fact models, business-oriented reference objects, transformation and mapping relations, and deliberately denormalized One Big Table (OBT) outputs.

The project also needs a CI guard against SQL that embeds physical table names. Hard-coded relation references couple models to a particular database/schema layout and bypass dbt's dependency graph, source declarations, environment routing, and lineage.

## Decisions

### 1. Model naming prefixes

Use the following prefixes as semantic model types:

| Prefix | Meaning | Intended use |
|---|---|---|
| `FCT_` | Fact | Fact tables in the curated layer, generally representing measurable business events or periodic snapshots at a declared grain |
| `DIM_` | Dimension | Conformed descriptive dimensions in the curated layer |
| `OBT_` | One Big Table | Deliberately denormalized, consumption-oriented tables that do not follow the project's Kimball dimensional pattern |
| `REF_` | Reference | Business-meaningful, reusable reference relations; may be denormalized and used by curated models |
| `TR_` | Transformation | Reusable transformation-stage relations that express a meaningful transformation boundary |
| `MAP_` | Mapping | Explicit mapping and crosswalk relations, such as source-to-canonical value mappings |

The prefix describes the model's role, not merely its materialization or physical location. A model should not receive a prefix just to satisfy a naming rule; its purpose must genuinely match the definition.

### 2. Layer placement

- `FCT_`, `DIM_`, and `OBT_` models belong in the curated layer by default.
- `REF_` models provide reusable business reference context and may be consumed by curated models. Their exact layer placement should follow ownership and reuse boundaries, rather than forcing every reference relation into curated.
- `TR_` models belong in the transformation/intermediate area.
- `MAP_` models belong with the layer that owns the mapping logic. Shared, governed mappings should be placed where multiple downstream domains can consume them consistently.

The prefix and directory structure should reinforce one another, but neither should be used as a substitute for model documentation. Every curated fact must document its grain.

### 3. OBT is an explicit modeling choice

An `OBT_` model is not a replacement for a well-designed dimensional model. It is a deliberate denormalized interface for a defined consumer or workload where a wide, flattened relation is useful.

Document the intended consumers, grain, refresh behavior, and reason for not exposing a Kimball-style fact/dimension interface. Avoid creating an OBT merely because joining dimensions is inconvenient.

### 4. CI check for hard-coded physical table references

Add a Python-based CI check that scans dbt SQL for literal physical relation references, including fully qualified names and other hard-coded table references in relation positions.

The intended dbt conventions are:

- Use `{{ source('source_name', 'table_name') }}` for declared upstream relations.
- Use `{{ ref('model_name') }}` for dbt-managed model dependencies.
- Do not embed environment-specific database, schema, or table names in model SQL.
- Keep unavoidable physical references in narrowly scoped, documented exceptions rather than silently allowing them.

The check should report the file, line number, and offending relation, and fail CI when an unapproved hard-coded relation is found. Any exception mechanism must be explicit, minimal, reviewable, and documented with a reason.

The scanner must avoid reporting relation-like text inside SQL comments and string literals. It should cover the relation contexts used by the project (for example, `FROM`, `JOIN`, and relevant DML relation positions), and tests should include quoted identifiers, comments, strings, CTEs, and dbt `ref()`/`source()` calls to control false positives.

The exact scanner implementation and detection grammar should be validated against representative project SQL before being treated as complete. Do not rely on a single broad regular expression that misclassifies arbitrary SQL text.

### 5. CI placement

Run the relation-reference check as a required pull-request validation alongside SQL linting and dbt parse/compile checks. It should run without Snowflake credentials and should not require a live warehouse.

The script should have unit tests for both prohibited and permitted patterns. CI output should be concise and actionable.

## Consequences

- Model names communicate semantic intent and support consistent navigation.
- OBT models are visible as intentional denormalized products rather than accidental wide tables.
- dbt's dependency graph remains the source of truth for model lineage.
- Hard-coded physical relation references are caught before merge.
- The Python scanner becomes a maintained piece of project tooling and must be tested as SQL patterns evolve.

## Open implementation details

1. Confirm whether prefix tokens should be represented uppercase in actual filenames or normalized to lowercase to match the repository's file naming convention.
2. Establish the exact allow-list policy after reviewing the first real exceptions.
3. Port or adapt the existing Python scanner if its implementation is available; otherwise implement and test the documented behavior above.
