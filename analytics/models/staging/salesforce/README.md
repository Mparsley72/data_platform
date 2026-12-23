# Salesforce staging

Columns follow the snake_case names that the Fivetran Salesforce connector delivers.

- Deleted records arrive with `is_deleted` set. The exception is `user`, where Fivetran sets `_fivetran_deleted`.
- `currency_iso_code` exists only when the Salesforce org has multi-currency enabled. Never sum amounts without grouping by currency.
- `opportunity_history` gets a row when the stage, amount, probability, or close date changes. `tr_opportunity_calculate_stage_durations` keeps only the stage changes.
