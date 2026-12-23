# ADR-007: Incremental Processing and History

- **Status:** Accepted
- **Date:** 2026-12-23
- **Related areas:** dbt incremental models, snapshots, Fivetran, data quality

## Context

Account transactions are the largest source, and daily balances multiply them by the calendar. Rebuilding both every hour would waste most of the compute. Incremental processing is harder than filtering to new rows, for three reasons:

- Transactions arrive late. One that posts today can take effect last week and change every balance since.
- RNA soft-deletes rows, and a merge never deletes anything.
- RNA keeps only the current state of a loan. Yesterday's delinquency cannot be queried today.

## Decisions

### 1. Filter on sync time, not on business time

Incremental models look for rows that Fivetran synced since the last run. Business dates such as `effective_date` say when something counts, not when the platform learned about it.

A reversal changes the meaning of the original transaction without updating it in RNA. `tr_account_transaction_classify` therefore exposes `last_changed_at`, the later of the two sync times, and `fct_account_transactions` filters on that.

The filter includes the boundary (`>=`). Rows from one sync can share a timestamp, and the merge makes reprocessing them harmless.

### 2. Rebuild balances per account, from the earliest affected day

For each account, `tr_account_calculate_daily_balances` starts from the earlier of two dates: the day after its last loaded balance, or the effective date of its oldest newly synced transaction. It takes the opening balance from the row before that date and recalculates forward.

A fixed lookback window was the simpler option. It would recalculate every account every day and still miss any correction older than the window.

### 3. Remove deleted transactions explicitly

`fct_account_transactions` runs `delete_source_deleted_rows` after each merge. The alternative was to keep deleted rows with a flag, which makes every consumer responsible for a filter that someone will forget.

### 4. Rebuild loan positions from a snapshot

`snap_rna__loan` stores every observed version of a loan. `fct_loan_daily_positions` derives daily rows from it. Appending the current state to the fact each day would have been simpler, but then a missed run would leave a permanent gap and a logic change could not be applied to the past.

### 5. Reconcile

`assert_daily_balances_reconcile_to_transactions` compares each account's latest balance with the sum of its transactions. Incremental balances carry forward, so without this test one missed change would stay wrong indefinitely.

### 6. No incremental predicates

Snowflake would scan fewer partitions if the merge looked only at recent dates. An old transaction updated outside that range would then be inserted again instead of updated. The models cluster on date and accept the wider scan until its cost is measured.

## Consequences

- Most runs touch one new day per account.
- Balance correctness depends on Fivetran updating `_fivetran_synced` whenever a row changes or is deleted.
- These cases need a full refresh:
  - RNA moves a transaction to a *later* effective date. The model sees the new date but not the old one. Reconciliation catches it.
  - An account's close date moves back past days that were already loaded. The extra rows remain, and reconciliation does not catch it, because the balance itself is correct.
  - The transaction category mapping changes.
- Snapshots are the only data in the platform that cannot be rebuilt.
