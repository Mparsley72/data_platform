# RNA intermediate models

| Model | Grain | Purpose |
|---|---|---|
| `ref_rna_customers` | Person or organization | One customer reference from two source entities, with namespaced keys such as `PERSON:123` |
| `ref_rna_accounts` | Account | Accounts with product classification |
| `tr_account_transaction_classify` | Transaction | Signs, categories, and reversal flags |
| `tr_account_calculate_daily_balances` | Deposit account and day | End-of-day balances derived from transactions |
| `tr_account_identify_dormant_accounts` | Open deposit account | Time since the customer last did something |
| `tr_loan_calculate_daily_delinquency` | Loan and day | Position and days past due, rebuilt from snapshots |
