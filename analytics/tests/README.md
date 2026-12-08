# dbt tests

Keep data tests focused on model contracts. Prioritize unique and not-null checks on declared keys; use relationships and accepted-values tests where they protect a meaningful constraint. One model properties YAML file per model. Confirm the selected dbt engine supports batch tests before enabling the project flag.


## Party identity mapping

`assert_no_conflicting_active_party_identity_mappings.sql` is a singular dbt test that fails when a source record has more than one active approved mapping at execution time. It checks current-state ambiguity; historical overlap validation and stewardship workflow controls remain separate follow-up work.
