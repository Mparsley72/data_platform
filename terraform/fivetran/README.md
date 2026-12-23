# Fivetran

| File | Contents |
|---|---|
| `destination.tf` | Snowflake destination, key-pair authentication |
| `rna.tf` | SQL Server connector, lands in `RAW.RNA_DBO` |
| `salesforce.tf` | Salesforce connector, lands in `RAW.SALESFORCE` |

- Both connectors sync every 15 minutes and start paused.
- RNA blocks new tables and columns until someone reviews them. Salesforce accepts new columns on selected objects but not new objects.
- `tax_identifier` and `date_of_birth` are excluded at the connector. Data that never lands does not need masking.

The table lists here must match the dbt source files in `analytics/models/staging`.
