# ADR-005: Focused dbt Data Testing and Batch Execution

- **Status:** Accepted
- **Date:** 2026-12-05
- **Related areas:** dbt data tests, CI/CD, Snowflake compute

## Context

The project should use tests to protect important data contracts without creating a large, noisy test suite. The highest-value baseline is key integrity: uniqueness and non-null guarantees on model identifiers and declared business keys. Additional tests should be added when they protect a specific, documented assumption.

The project should use dbt v2 batch data testing to reduce warehouse queries for compatible tests.

## Decisions

### 1. Keep the baseline small and meaningful

- Every model should identify its primary or business key where one exists.
- Apply both `unique` and `not_null` to that key when the key is expected to uniquely identify every row.
- For composite keys, test the combination rather than incorrectly asserting that each component is individually unique. Prefer a supported composite uniqueness test or a stable model-generated key when that is the model's established design.
- Add `relationships` tests only where referential integrity is a meaningful contract and the referenced relation is the appropriate authority.
- Add `accepted_values` only for genuinely constrained domains. Do not enumerate values that are expected to evolve without a controlled contract.
- Add other tests only to protect a specific business rule, source assumption, or known failure mode.

Do not add tests merely to increase coverage counts. Avoid duplicating the same assertion at every layer when it is already enforced at the right boundary.

### 2. Use dbt v2 batch tests

Enable batch tests for project builds and test runs using the project-level flag:

```yaml
# dbt_project.yml
flags:
  batch_tests: true
```

The equivalent CLI option is `--batch-tests` on `dbt build` or `dbt test`.

Batching groups compatible `unique` tests attached to the same model into one query per test type, and does the same for compatible `not_null` tests. Each configured test retains its own pass/fail result. Batching is not a universal SQL query merger: tests with non-default configurations or unsupported test types execute separately.

### 3. Keep batching-compatible tests simple

For baseline key tests, use the standard `unique` and `not_null` configurations unless there is a concrete reason to customize behavior. Configurations such as severity thresholds, custom failure calculations, limits, filters, or stored failures can exclude a test from batching. Do not add these options by default.

### 4. Test at the right boundary

- Validate source assumptions close to the source boundary where practical.
- Validate model keys and model-specific contracts on the model that owns them.
- Avoid re-testing every upstream property on every downstream model without a clear reason.
- Keep one properties YAML file per model, consistent with ADR-003.

### 5. Version and execution requirements

Batch tests are a dbt engine capability that depends on version support. This repository enables the example flag for design visibility, but no dbt engine is pinned or run here and no CI or deployment execution is claimed.

## Consequences

- The test suite prioritizes uniqueness and nullability over broad, low-value coverage.
- Compatible tests issue fewer warehouse queries while retaining individual test results.
- Test exceptions remain deliberate and reviewable.
- The repository avoids claiming that every test type is batched.

## References

- dbt documentation: [Batch tests](https://docs.getdbt.com/reference/global-configs/batch-tests?version=2)
- dbt documentation: [Add data tests to your DAG](https://docs.getdbt.com/docs/build/data-tests)


## Implementation (2026-12-23)

- Data tests check the data. Unit tests check the logic, on fixed inputs. Models with a business rule that could be subtly wrong have a unit test: dormancy, delinquency buckets, daily balances, reversals, stage durations, and primary ownership.
- Composite keys use `dbt_utils.unique_combination_of_columns`.
- `assert_daily_balances_reconcile_to_transactions` compares incremental balances with the full transaction history. It is the most expensive test in the project, and it guards the one model that can be wrong without failing.
- `batch_tests` takes effect on dbt v2. Version 1.12 accepts the flag and runs tests individually.
