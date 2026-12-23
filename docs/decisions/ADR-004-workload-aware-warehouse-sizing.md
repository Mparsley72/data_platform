# ADR-004: Workload-Aware Snowflake Warehouse Sizing

- **Status:** Accepted
- **Date:** 2026-12-05
- **Related areas:** Snowflake compute, dbt model configuration, Terraform, CI/CD

## Context

The project should demonstrate that Snowflake compute is sized according to workload rather than assigning every model the same warehouse. It should include at least two warehouse sizes and make the model-to-warehouse choice explicit, reviewable, and reproducible.

## Decisions

### 1. Provide small and medium warehouses

Provision at least two Snowflake virtual warehouses for dbt execution:

| Warehouse | Size | Intended workload |
|---|---|---|
| `ANALYTICS_SMALL_WH` | Small | Default for the majority of dbt models and routine development/build workloads |
| `ANALYTICS_MEDIUM_WH` | Medium | Models with demonstrated higher compute or runtime requirements |

Names are illustrative project conventions and should be kept consistent across Terraform, dbt configuration, and documentation.

### 2. Small is the default

The standard dbt target uses the small warehouse. Models should not be assigned to the medium warehouse merely because they are important, frequently used, or expected to grow.

### 3. Medium is an explicit model-level exception

Use the Snowflake adapter's native `snowflake_warehouse` model configuration. The default warehouse is set in the dbt profile; a model-level configuration overrides it for that model. The adapter switches to the configured warehouse before running the model and restores the previous warehouse afterward.

For example, keep the small warehouse as the profile default and override only the larger model:

```yaml
# dbt_project.yml
models:
  data_platform:
    +snowflake_warehouse: ANALYTICS_SMALL_WH
    curated:
      fct_large_periodic_activity:
        +snowflake_warehouse: ANALYTICS_MEDIUM_WH
```

The same setting can be applied to an individual model in its SQL `config()` block or in its model properties YAML. Prefer the project-level default plus narrowly scoped overrides so the sizing policy is easy to audit. This is a native dbt-snowflake capability; no custom macro, metadata convention, selector, or separate job is required for ordinary model execution. Tests can also have their own `snowflake_warehouse` configuration where useful.

### 4. Make the assignment observable

The repository should document:
- The profile's default warehouse and the criteria for a model-level override.
- Which models are assigned to medium and why.
- The use of `snowflake_warehouse` in `dbt_project.yml`, model properties, or SQL model configuration.
- How developers can override the warehouse for controlled testing without committing environment-specific values.

Warehouse selection should be visible in model configuration or execution configuration and reviewable in pull requests.

### 5. Right-size based on evidence

The medium tier is a capacity option, not a performance guarantee. Assignments should be supported by observed runtime, resource contention, query profile evidence, data volume, or a known workload characteristic. Revisit assignments as models and volumes change.

Do not use a larger warehouse as a substitute for correcting inefficient SQL, poor model grain, unnecessary scans, or avoidable recomputation.

### 6. Terraform ownership

Define both warehouses in the shared Terraform project under the Snowflake area. Keep warehouse properties such as size, auto-suspend, auto-resume, and scaling policy explicit and reviewable. Environment-specific differences should be expressed through Terraform variables or environment configuration, not duplicated resource definitions without a reason.

No credentials or account-specific secrets belong in the repository. This ADR does not authorize a Terraform apply or require a live Snowflake account.

## Consequences

- The default execution path uses smaller compute for routine workloads.
- Larger workloads have a documented path to more compute.
- Warehouse assignment becomes an explicit engineering decision rather than an ad hoc user setting.
- The project can demonstrate cost-aware workload management.
- Model-level warehouse selection uses the supported Snowflake adapter configuration and remains visible in dbt project/model config.

## Open implementation details

1. Pin and validate the selected dbt-snowflake version in CI, including a small integration check that confirms model-level warehouse switching.
2. Decide whether any special Dynamic Table initialization or refresh warehouse settings are needed; these are separate from ordinary model execution.
3. Set concrete auto-suspend and scaling values only after defining the intended workload and environment behavior.


## Implementation (2026-12-23)

| Model on medium | Reason |
|---|---|
| `tr_account_calculate_daily_balances` | A full refresh creates one row per account per day since opening and runs a window function over the result |

- This assignment rests on a known workload characteristic, not on measured runtimes. Compare query profiles on both sizes after the first full refresh.
- `DBT_DEFAULT_WAREHOUSE` and `DBT_HEAVY_WAREHOUSE` override the two tiers for a single run.
- Warehouses suspend after 60 seconds. The dbt and reporting warehouses share a monthly credit limit; ingestion has none, because stopping it would make every dataset stale.
- Reporting and Dynamic Table refreshes each have an extra-small warehouse, so neither competes with dbt.
- UAT cannot use medium. dbt Cloud points `DBT_HEAVY_WAREHOUSE` at small there, because empty builds do not need more.
