# RNA customer reference

ref_rna_customers is the unified RNA customer reference. RNA's source entities
remain separate in staging:

- stg_rna__person represents natural persons.
- stg_rna__org represents organizations.

The intermediate reference unions those entities at one row per non-deleted
source record. It does not pretend RNA has a native customer table, and it does
not combine customers with financial accounts.

rna_customer_id is namespaced to prevent overlapping source keys:
PERSON:<person_id> and ORG:<org_id>. The same key is carried by the
stewarded identity crosswalk and used by dim_customer.

The source table and column names are illustrative until compared with an
actual RNA extract. Confirm whether all non-deleted PERSON and ORG rows qualify
as customers, as well as the source status and deletion semantics, before
production use.
