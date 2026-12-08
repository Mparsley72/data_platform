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

The first contract enriches Salesforce Accounts with a minimal RNA customer
relationship status. No activation, Salesforce write, or live sync is
configured by this repository.
