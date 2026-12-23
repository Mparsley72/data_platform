# Curated models

| Model | Grain |
|---|---|
| `dim_customers` | RNA person or organization |
| `dim_financial_accounts` | RNA account |
| `dim_branches` | Branch |
| `dim_dates` | Day |
| `dim_salesforce_accounts` | Salesforce Account (a CRM organization, not a bank account) |
| `dim_salesforce_users` | Salesforce user |
| `fct_account_transactions` | Transaction |
| `fct_account_daily_balances` | Deposit account and day |
| `fct_loan_daily_positions` | Loan and day |
| `fct_opportunities` | Salesforce Opportunity |
| `fct_opportunity_stage_history` | Opportunity stage entry |
| `obt_customer_deposit_activity` | Customer, month, and currency |

Balances and principal are semi-additive: sum them across accounts, never across days.
