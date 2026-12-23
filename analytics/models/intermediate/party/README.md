# Party identity

- `map_party_source_identity` links source records to an enterprise party. The matches come from a stewarded crosswalk. dbt does not match on names or email, and it does not approve anything.
- `map_account_customers` links bank accounts to the customers who own, sign for, or guarantee them, and picks one primary owner so balances can be counted once.
