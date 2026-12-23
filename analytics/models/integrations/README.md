# Integrations

This layer contains outbound datasets shaped for named operational consumers,
not general-purpose analytical marts.

## Design rules

- Consume curated models and approved intermediate mappings; do not duplicate business logic or perform identity matching here.
- Treat each model as a versioned interface: document its target object, grain, field meaning, nullability, ownership, and refresh expectations.
- Include only fields approved for the destination and its users. Do not send balances, transaction details, or sensitive personal information merely because they are available.
- Preserve source-of-truth ownership. RNA remains authoritative for banking customer status; Salesforce remains the system of engagement for sales activity.
- Exclude ambiguous, pending, rejected, expired, and deleted identity mappings.
- Reverse ETL configuration and delivery are managed outside dbt. These models define the Snowflake-side contract only.

## Salesforce

| Model | Destination object | Key |
|---|---|---|
| `salesforce__account_customer_status` | Account | `salesforce_account_id` |
| `salesforce__contact_customer_status` | Contact | `salesforce_contact_id` |

The `salesforce_customer_status_activation` exposure records the reverse ETL job
that reads both, so a breaking change shows up in lineage before it ships.
