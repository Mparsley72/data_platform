# Macros

| Macro | Purpose |
|---|---|
| `fivetran/fivetran_is_deleted` | Turns Fivetran's nullable deletion marker into a boolean. |
| `fivetran/delete_source_deleted_rows` | Post-hook that removes soft-deleted source rows from an incremental table, which a merge cannot do. |
| `governance/apply_pii_tags` | Post-hook that applies the Snowflake PII tag to columns with `config.meta.pii` (ADR-009). |
| `history/current_record` | Filters a snapshot to its open rows. |
| `history/is_effective` | Filters effective-dated rows to those in force now, with an inclusive start and exclusive end. |
| `project/business_date` | Current date in the bank's time zone, or the `as_of_date` var. Use it instead of `current_date`. |
| `project/generate_schema_name` | Prefixes development schemas with the developer's name and keeps dbt Cloud pull request builds in their own schema. |
| `snowflake/configure_dynamic_table` | Lets Snowflake schedule refreshes in production and dbt trigger them elsewhere (ADR-010). |

To select every column except a few, use `dbt_utils.star` rather than a project macro. The snapshots use it to leave out sync metadata.
