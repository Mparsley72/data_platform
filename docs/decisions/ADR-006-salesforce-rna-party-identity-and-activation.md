# ADR-006: Salesforce and RNA party identity and activation

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

The platform needs to demonstrate a customer lifecycle across Salesforce sales engagement and RNA banking relationships. The same real-world organization or person may be represented in both systems, but record identifiers and lifecycle semantics differ. Salesforce Accounts are CRM organizations; RNA PERSON and ORG records are party entities; RNA financial accounts are separate financial products or relationships.

## Decision

- Treat Salesforce as the system of engagement for sales activity.
- In this conceptual example, treat RNA as the system of record for banking customer and financial relationship status.
- Model RNA PERSON and ORG as separate source entities and staging models; do not assume RNA has a native CUSTOMER source table.
- Build the intermediate ref_rna_customers reference by combining eligible person and organization records into one row per source party.
- Namespace RNA customer identifiers as PERSON:<person_id> and ORG:<org_id> so source keys cannot collide.
- Represent cross-system identity through an effective-dated, stewarded crosswalk with a stable enterprise party_id.
- Build the crosswalk into an intermediate MAP_ model; do not hide matching rules in downstream joins or infer identity from names or email alone.
- Keep curated customer and party representations separate from source-specific Salesforce Account and RNA financial-account concepts.
- Add an integrations/ model layer for destination-specific outbound contracts. These models consume governed upstream logic and expose only approved attributes.
- Keep reverse ETL delivery, destination writes, and operational activation outside dbt model execution.

## Consequences

- Mapping approval, conflict resolution, and effective dating require an explicit stewardship process.
- The illustrative design treats every non-deleted PERSON and ORG row as a customer. This rule is unverified and the project is never intended for production or deployment.
- Unmatched RNA customers may use a namespaced RNA-local key, which must not be mistaken for a cross-system match.
- Integration models need stable destination keys, documented grain, and controlled field lists.
- Security review and destination permissions are prerequisites for activation.
- Source contracts remain illustrative until actual RNA and Salesforce schemas are verified.


## Implementation (2026-12-23)

- `map_account_customers` connects RNA financial accounts to customers through their roles and marks one primary owner per account.
- `salesforce__contact_customer_status` extends activation from Accounts to Contacts. It accepts only mappings to an RNA person.
- `mart_crm_customer_acquisition` reports won opportunities that have no approved match, which gives stewards a work queue.
- Two singular tests check that a source record never resolves to two parties, today or at any past moment.
