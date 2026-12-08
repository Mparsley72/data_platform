# Repository and Model Architecture

## Repository boundary

The repository root is the platform boundary. Do not add another nested `data_platform/` directory.

```text
data_platform/
├── analytics/
│   ├── models/
│   │   ├── staging/                 # source-aligned contracts
│   │   │   ├── salesforce/
│   │   │   ├── rna/
│   │   │   └── google_analytics/
│   │   ├── intermediate/            # reusable logic and mappings
│   │   │   ├── salesforce/
│   │   │   ├── party/
│   │   │   └── google_analytics/
│   │   ├── curated/
│   │   │   ├── dimensions/
│   │   │   ├── facts/
│   │   │   └── obt/
│   │   ├── marts/                   # analytical distribution products
│   │   └── integrations/             # destination-specific outbound contracts
│   │       └── salesforce/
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

Directories are added with their first substantive files; avoid empty scaffolding without a defined purpose.

## dbt model layers

### Staging

Organized by source system. Staging models provide a stable interface over replicated relations. Keep transformations limited to source-aligned cleanup, renaming, casting, and deletion metadata normalization.

### Intermediate

Organized by source system when transformations remain source-specific. This layer owns reusable transformations, business logic, reference relations (`REF_`), mapping relations (`MAP_`), and transformation models (`TR_`). Use a deliberate business-domain subfolder such as `party` for cross-system identity logic.

### Curated

Organized only by model type: `dimensions/` for dimensions (`DIM_`), `facts/` for facts at a declared grain (`FCT_`), and `obt/` for intentional denormalized products (`OBT_`). Reference and mapping models default to intermediate.

### Marts

Organized by consuming business domain. Marts are governed analytical products with documented ownership, grain, intended consumers, schema expectations, and access requirements. They should normally depend on curated models. A direct intermediate dependency is permitted when it materially simplifies delivery; document the reason rather than creating an artificial passthrough.

### Integrations

Organized by destination system. Integration models are outbound contracts, not general-purpose marts. They consume curated models and approved mappings, document destination keys and grain, expose only approved fields, and preserve system-of-record ownership. dbt builds the Snowflake-side dataset; a separately configured activation process handles delivery and destination writes.

## Naming and documentation

- Use the semantic prefixes defined in ADR-003.
- After a transformation prefix, put the business subject first and operation second: `TR_ACCOUNT_CALCULATE_DAILY_BALANCES`.
- Keep actual dbt filenames lowercase with underscores; uppercase prefixes describe semantic tokens, not filesystem paths.
- Each model has exactly one colocated properties YAML file with the same basename.
- Use dbt `ref()` and `source()` for dependencies; do not hard-code physical relation names.

## Terraform boundary

Terraform is a peer project to analytics. Keep separate platform roots for `dbt_cloud/`, `snowflake/`, and `fivetran/`. Separate reusable modules from environment-specific roots only where there is a real reuse boundary. Keep state and provider configuration isolated by platform and environment.

## Git promotion

- `main`: reviewed baseline.
- `stage`: integration branch.
- `feature/*`: short-lived implementation branches.

Feature work is reviewed into `stage`; validated integration work is promoted to `main`. Do not commit directly to `main`.
