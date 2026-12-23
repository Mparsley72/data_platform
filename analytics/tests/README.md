# Singular tests

Generic and unit tests live in each model's properties file. This directory holds rules that span rows or models.

| Test | Protects against |
|---|---|
| `assert_daily_balances_reconcile_to_transactions` | The incremental balance model missing a change and carrying the error forward |
| `assert_no_conflicting_active_party_identity_mappings` | One source record resolving to two parties today |
| `assert_no_overlapping_party_identity_mappings` | One source record resolving to two parties at any past moment |
