# Seeds

Small reference data that changes through code review. Customer data, source extracts, and credentials never belong here.

| Seed | Grain | Owner |
|---|---|---|
| `map_transaction_type_category` | One row per RNA transaction type code | Deposit Operations |
| `ref_delinquency_buckets` | One row per days-past-due range | Credit Risk |

After changing `map_transaction_type_category`, run a full refresh of `fct_account_transactions`, which stores the category.
