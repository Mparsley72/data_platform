# Salesforce and RNA customer lifecycle

## Purpose

Demonstrate how sales engagement in Salesforce connects to established customer relationships in RNA. Snowflake and dbt provide governed identity resolution and analytics; a controlled outbound integration makes selected RNA-derived attributes available to Salesforce users.

RNA is the banking system of record for customer and financial relationships. Salesforce is the system of engagement for leads, organizations, contacts, opportunities, and sales activity. A Salesforce Account is not an RNA customer, and neither is an RNA financial account.

## Business journey

1. A dealership, merchant, or individual prospect is created and worked in Salesforce.
2. Sales activity progresses through Salesforce leads, accounts, contacts, opportunities, and related people.
3. RNA stores natural-person and organization party records separately in PERSON and ORG.
4. The intermediate ref_rna_customers model creates a unified customer reference from those source entities, using namespaced RNA keys.
5. A governed identity crosswalk links Salesforce records to the RNA customer reference and a stable enterprise party key.
6. Curated dbt models represent the customer relationship consistently.
7. A Salesforce integration model exposes a deliberately limited set of RNA-derived attributes for sales-team context.

The outbound contracts cover Salesforce Accounts and Contacts. `mart_crm_customer_acquisition` follows a converted lead through to the first bank account it opens. Bank accounts, transactions, and loans are described in [Banking pipeline](banking-pipeline.md).

## RNA source and customer reference

The illustrative RNA source contract assumes a SQL Server database replicated by Fivetran every 15 minutes. Separate PERSON and ORG tables are expected in the source `dbo` schema; with the example `rna` schema prefix, the assumed Snowflake landing schema is `rna_dbo`. Staging standardizes each entity independently in stg_rna__person and stg_rna__org.

ref_rna_customers is the intermediate customer reference; there is no assumed native RNA CUSTOMER table. It unions non-deleted person and organization records at one row per source entity. The customer key is namespaced to prevent key collisions: PERSON:<person_id> or ORG:<org_id>. The model carries source_record_type and source_record_id so the native source entity remains traceable.

The first-pass contract treats each non-deleted PERSON and ORG record as a customer. Eligibility and source status semantics are illustrative and unverified. An RNA financial account is a separate relationship/product and must not be substituted for a person, organization, or customer.

## Identity mapping contract

rna.customer_identity_crosswalk is a stewarded crosswalk. It may be delivered as a governed reference dataset rather than maintained by the transactional RNA application. Each mapping records source system, source entity type, source record ID, the namespaced RNA customer ID when known, enterprise party ID, match method, approval status, effective dates, and reviewer.

map_party_source_identity includes approved, non-deleted mappings while retaining effective-dated history. For RNA source records, source_record_type is PERSON or ORG. It does not perform fuzzy matching, infer identity from names or email addresses, or approve its own matches. A separate stewardship process must resolve conflicts and populate the crosswalk.

For RNA customers without a stewarded enterprise party key, dim_customers uses a namespaced RNA-local fallback (RNA:PERSON:<id> or RNA:ORG:<id>). This fallback is not evidence that a Salesforce record represents the same party.

## Outbound Salesforce contract

salesforce__account_customer_status produces one row per Salesforce Account with an approved mapping in force, and salesforce__contact_customer_status does the same for Contacts. The Account contract exposes the RNA customer identifier, customer type, customer status, party key, and match method. It intentionally excludes balances, transaction data, and sensitive personal attributes.

These models are Snowflake-side contracts only. Fivetran activation, Salesforce field mapping, write permissions, retries, deletion behavior, and operational monitoring must be designed and configured separately. Building them does not cause data to be written back to Salesforce.

## Assumptions requiring validation

- RNA PERSON and ORG table names and field names are illustrative and must be verified.
- Every non-deleted PERSON and ORG record is treated as a customer in this reference design; validate that population rule.
- The source status fields represent a comparable customer relationship status; confirm or replace with a governed mapping.
- The crosswalk is governed, effective-dated, and approved by an authorized business process.
- Actual Salesforce Account fields and destination custom fields must be verified before activation.
- The current-state integration uses current_timestamp() to select mappings effective at execution time. Historical reporting should use an explicit as-of timestamp.
- Source deletion metadata and retention semantics must be confirmed for each replicated object.

## Security and ownership

The contract exposes only attributes approved for Salesforce consumption. RNA remains authoritative for customer relationship status; Salesforce users may consume that status for sales context but must not update it as if Salesforce owned the banking relationship. Masking and access roles are described in ADR-009.
