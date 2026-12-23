# RNA staging

RNA is the core banking system. Fivetran replicates it from SQL Server, and the connector's `rna` prefix plus the `dbo` source schema gives the landing schema `rna_dbo`.

- People and organizations are separate tables. RNA has no customer table; `ref_rna_customers` builds that concept.
- `account` holds every product family. `loan` extends it with servicing state, one row per loan account.
- `is_deleted` is true when either RNA or Fivetran marks a row as deleted. Staging keeps deleted rows, and later layers filter them.
- `tax_identifier` and `date_of_birth` are blocked in the connector and never reach Snowflake.
