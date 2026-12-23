# Banking pipeline

```mermaid
flowchart LR
    txn[stg account_transaction] --> cls[tr_account_transaction_classify]
    seed[map_transaction_type_category] --> cls
    cls --> bal[tr_account_calculate_daily_balances]
    cls --> dorm[tr_account_identify_dormant_accounts]
    cls --> ftxn[fct_account_transactions]
    bal --> fbal[fct_account_daily_balances]
    loan[stg loan] --> snap[snap_rna__loan] --> del[tr_loan_calculate_daily_delinquency] --> floan[fct_loan_daily_positions]
    fbal --> branch[mart_deposits_daily_balances_by_branch]
    fbal --> obt[obt_customer_deposit_activity]
    ftxn --> obt
    dorm --> dormant[mart_deposits_dormant_accounts]
    floan --> delinq[mart_lending_delinquency_by_month]
    fbal --> rel[mart_customer_relationship_summary]
    floan --> rel
```

## Two kinds of balance

**Deposit balances are calculated** from transactions. RNA stores the current balance, but history, late postings, and corrections need the transactions behind it.

**Loan balances are observed.** Principal, due dates, and past-due amounts depend on servicing rules such as payment allocation, deferrals, and modifications. Recalculating them would create a second and competing version of the servicing system, so the platform records what RNA reports each day.

## Ownership

An account can have several owners, signers, and guarantors. `map_account_customers` keeps every active role and marks one primary owner: the `PRIMARY` role if there is one, otherwise the longest-standing joint owner. Customer totals count each account once, for its primary owner. Reports about everyone attached to an account should use the map directly.

## Dormancy

Only activity the customer starts resets the clock. Interest, fees, and automated credits do not count, and neither does a transaction that was reversed. The threshold is one internal value in `vars.yml`. State escheatment rules differ by state and account type and are not modeled.

## Delinquency

Days past due counts from the oldest unpaid due date to the end of the position date, and only while an amount is past due. Charged-off loans stay in the fact and are excluded from the delinquency mart.
