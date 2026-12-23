{{ config(materialized='semantic_view', create_or_alter=true) }}

TABLES (
    balances AS {{ ref('fct_account_daily_balances').render() }}
        PRIMARY KEY (account_id, balance_date)
        COMMENT = 'One row per deposit account per day',
    branches AS {{ ref('dim_branches').render() }}
        PRIMARY KEY (branch_id)
)
RELATIONSHIPS (
    balance_branch AS balances (branch_id) REFERENCES branches
)
DIMENSIONS (
    balances.as_of_date AS balances.balance_date,
    balances.product AS balances.product_type,
    balances.currency AS balances.currency_code
        COMMENT = 'Always group or filter by currency before summing amounts',
    branches.branch AS branches.branch_name,
    branches.region AS branches.region_name
)
METRICS (
    balances.total_balance NON ADDITIVE BY (as_of_date ASC NULLS FIRST) AS SUM(balances.ending_balance)
        COMMENT = 'Balance on the last day in the selected period',
    balances.net_flow AS SUM(balances.net_activity_amount)
)
COMMENT = 'Deposit balances by day, branch, and product'
