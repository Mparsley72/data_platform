# Repository and Model Architecture

## Repository boundary

The repository root is the platform boundary. Do not add another nested `data_platform/` directory.

```text
data_platform/
├── analytics/                 # the complete dbt project
│   ├── models/
│   │   ├── staging/
│   │   │   ├── salesforce/
│   │   │   ├── google_analytics/
│   │   │   └── banking/
│   │   ├── intermediate/
│   │   │   ├── salesforce/
│   │   │   ├── google_analytics/
│   │   │   └── banking/
│   │   ├── curated/
│   │   │   ├── dimensions/
│   │   │   ├── facts/
│   │   │   └── obt/
│   │   └── marts/
│   │       ├── deposits/
│   │       ├── lending/
│   │       ├── customer/
│   │       └── finance/
│   ├── macros/
│   ├── tests/
│   ├── snapshots/
│   ├── seeds/
│   └── analyses/
├── terraform/
│   ├── dbt_cloud/
│   ├── snowflake/
│   └── fivetran/
├── scripts/
│   └── ci/
├── docs/
│   ├── decisions/
│   ├── architecture/
│   └── design/
└── .github/
    └── workflows/
```

The tree describes the intended organization. Directories are added with their first substantive files; avoid empty scaffolding that has no defined purpose.

## dbt model layers

### Staging

Organized by source system. Staging models provide a stable, consistently named interface over replicated source relations. Keep transformations limited to source-aligned cleanup, renaming, casting, and deletion metadata normalization.

### Intermediate

Also organized by source system when the transformation remains source-specific. This layer owns reusable transformations, business logic, reference relations (`REF_`), mapping relations (`MAP_`), and transformation models (`TR_`). For genuinely cross-system transformations, use a deliberate business-domain subfolder rather than assigning an artificial source owner.

### Curated

Organized only by model type:
- `dimensions/`: conformed dimensions (`DIM_`)
- `facts/`: facts at a declared grain (`FCT_`)
- `obt/`: intentional denormalized products (`OBT_`)

Reference and mapping models are not additional curated folders; their default home is intermediate.

### Marts

Organized by consuming business domain. Marts are governed distribution products with documented ownership, grain, intended consumers, schema expectations, and access requirements.

A mart should normally depend on curated models. A direct intermediate-to-marts dependency is permitted when it materially simplifies delivery or avoids an artificial abstraction. Document the reason in the model or its documentation. This is a pragmatic exception, not a requirement to force every dependency through curated.

## Naming and documentation

- Use the semantic prefixes defined in ADR-003.
- After a transformation prefix, put the business subject first and the operation second: `TR_ACCOUNT_CALCULATE_DAILY_BALANCES`.
- Keep actual dbt filenames lowercase and use underscores; the uppercase prefixes in the naming standard describe semantic tokens, not a requirement for uppercase filesystem paths.
- Each model has exactly one colocated properties YAML file with the same basename.
- Use dbt `ref()` and `source()` for dependencies; do not hard-code physical relation names.

## Terraform boundary

Terraform is a peer project to analytics, not a subdirectory of the dbt project. Keep separate platform roots for `dbt_cloud/`, `snowflake/`, and `fivetran/`. Within each platform, separate reusable modules from environment-specific root configurations when there is a real reuse boundary. Keep state and provider configuration isolated by platform/environment; do not combine unrelated providers into one monolithic root.

## Git promotion

- `main`: reviewed baseline.
- `stage`: integration branch.
- `feature/*`: short-lived implementation branches.

Feature work is reviewed into `stage`; validated integration work is promoted to `main`. Do not commit directly to `main`.
