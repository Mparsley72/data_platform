# ADR-009: PII Classification and Masking

- **Status:** Accepted
- **Date:** 2026-12-23
- **Related areas:** Snowflake governance, dbt, Terraform, Fivetran

## Context

RNA and Salesforce contain names, contact details, and account numbers. Developers need production-shaped data but not the identities in it, and most consumers need neither. Attaching a masking policy to each column by hand does not hold up: dbt replaces relations constantly, and every new model is a chance to forget one.

## Decisions

### 1. Do not land what is not needed

Tax identifiers and dates of birth are excluded in the Fivetran connector. RNA blocks new columns by default, so a new sensitive column cannot arrive unnoticed.

### 2. One tag, one policy

Terraform creates the tag `GOVERNANCE.TAGS.PII` and attaches one masking policy to it. The policy reads the tag value to choose a mask: emails keep their domain, account numbers keep four digits, and everything else is hidden.

### 3. Classify next to the column definition

A column is classified in its model's properties file:

```yaml
- name: email_address
  config:
    meta:
      pii: EMAIL
```

The `apply_pii_tags` post-hook sets the tag when dbt builds the staging model. Classification is reviewed in the same pull request that adds the column.

### 4. Let the tag propagate

The tag uses Snowflake's `ON_DEPENDENCY_AND_DATA_MOVEMENT` propagation, so tables built from a tagged column inherit it. Downstream models do not repeat the classification.

### 5. Clear values are the exception

Only production dbt, Fivetran's ingest role, and `ANALYTICS_PII_READER` see clear values. Development, UAT, and test roles see masked ones. No model joins or filters on PII, so masked environments produce the same row counts.

### 6. Carry less

Contact details stop at staging and the snapshots. Curated customers carry a name and no email or phone. Integration models carry no PII, with the exception of the account name that Salesforce already holds.

## Consequences

- Adding PII takes one line of YAML, and leaving it out is visible in review.
- Tag-based masking and propagation require Snowflake Enterprise Edition.
- Propagation follows columns, not meaning. A name that is concatenated into another column should be checked after the first build.
- `RAW` columns are tagged by Terraform only after Fivetran has created them. The order of operations is in the Snowflake Terraform README.
- Masking does not limit which rows a role can see. Row access policies are future work.
