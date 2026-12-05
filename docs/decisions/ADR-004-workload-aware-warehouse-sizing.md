# ADR-004: Workload-Aware Snowflake Warehouse Sizing

- **Status:** Proposed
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

A model that needs more compute may declare the medium warehouse through dbt model configuration. The implementation should use a centralized, project-owned configuration mechanism, such as a model meta field and a macro or execution selector that resolves the configured warehouse.

Illustrative intent:

```yaml
models:
  data_platform:
    curated:
      +meta:
        warehouse_tier: small
      fct_large_periodic_activity:
        +meta:
          warehouse_tier: medium
```

This is illustrative configuration, not a claim that dbt automatically changes the active Snowflake warehouse per model. The implementation must validate the selected mechanism against the dbt version and execution behavior. If model-level warehouse switching is not reliably supported in a single invocation, use separate selectors/jobs or another explicit execution boundary rather than implying per-model switching that does not occur.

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
