# Party identity mapping

map_party_source_identity exposes approved, effective-dated mappings from
source records to a stable enterprise party key. The source crosswalk is a
stewarded contract; dbt does not perform fuzzy matching or approve records.

Mapping grain is one source record per effective mapping version. RNA source
record types are PERSON and ORG; their namespaced rna_customer_id values are
defined by ref_rna_customers. Salesforce source record types include ACCOUNT
and CONTACT. The same enterprise party key can therefore connect records
across systems without treating their native identifiers as interchangeable.

The singular test assert_no_conflicting_active_party_identity_mappings guards
the current effective mapping set. It does not replace cross-period overlap
checks or the business stewardship process that approves mappings.
