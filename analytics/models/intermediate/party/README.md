# Party identity mapping

map_party_source_identity exposes approved, effective-dated mappings from
source records to a stable enterprise party key. The source crosswalk is a
stewarded contract; dbt does not perform fuzzy matching or approve records.

Mapping grain is one source record per effective mapping version. Add tests
for overlapping effective periods and conflicting party assignments once the
source contract and stewardship workflow are validated.


The singular test `assert_no_conflicting_active_party_identity_mappings` guards the current effective mapping set. It does not replace cross-period overlap checks or the business stewardship process that approves mappings.
