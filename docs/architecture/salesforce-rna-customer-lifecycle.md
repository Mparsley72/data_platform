# Salesforce and RNA customer lifecycle

## Purpose

Demonstrate how sales engagement in Salesforce connects to established customer relationships in RNA. Snowflake and dbt provide governed identity resolution and analytics; a controlled outbound integration makes selected RNA-derived attributes available to Salesforce users.

RNA is the banking system of record for customer and financial relationships. Salesforce is the system of engagement for leads, organizations, contacts, opportunities, and sales activity. A Salesforce Account is not an RNA customer, and neither is an RNA financial account.

## Business journey

1. A dealership, merchant, or individual prospect is created and worked in Salesforce.
2. Sales activity progresses through Salesforce leads, accounts, contacts, and opportunities.
3. Once established, RNA may hold an individual or organization as a customer, with separate banking accounts and products.
4. A governed identity crosswalk links the Salesforce record to the RNA customer and a stable enterprise party key.
5. Curated dbt models represent the customer relationship consistently.
6. A Salesforce integration model exposes a deliberately limited set of RNA-derived attributes for sales-team context.

The first implementation focuses on Salesforce Account to RNA Customer mapping. Contact-to-person mapping, loans, transactions, and POS activation are subsequent extensions—not assumptions embedded in this initial contract.

## Identity mapping contract

`rna.customer_identity_crosswalk` is an illustrative contract for a stewarded crosswalk. It may be delivered as a governed reference dataset rather than maintained by the transactional RNA application. Each mapping records source system, source entity type, source record ID, RNA customer ID when known, enterprise party ID, match method, approval status, effective dates, and reviewer.

`map_party_source_identity` includes approved, non-deleted mappings while retaining effective-dated history. It does not perform fuzzy matching, infer identity from names or email addresses, or approve its own matches. A separate stewardship process must resolve conflicts and populate the crosswalk.

For RNA customers without a stewarded enterprise party key, `dim_customer` uses a namespaced RNA-local fallback (`RNA:<customer_id>`). This fallback is not evidence that a Salesforce record represents the same party.

## Outbound Salesforce contract

`integrations/salesforce/salesforce__account_customer_status` produces one row per currently eligible Salesforce Account mapping. It exposes the RNA customer identifier, customer type, customer status, party key, and match method. It intentionally excludes balances, transaction data, and sensitive personal attributes.

The model is a Snowflake-side dataset contract only. Fivetran activation, Salesforce field mapping, write permissions, retries, deletion behavior, and operational monitoring must be designed and configured separately. Building this model does not cause data to be written back to Salesforce.

## Assumptions requiring validation

- RNA customer table and field names are illustrative and must be verified.
- RNA supports customer records for both people and organizations; actual customer type values must be confirmed.
- The crosswalk is governed, effective-dated, and approved by an authorized business process.
- Actual Salesforce Account fields and destination custom fields must be verified before activation.
- The current-state integration uses `current_timestamp()` to select mappings effective at execution time. Historical reporting should use an explicit as-of timestamp.
- Source deletion metadata and retention semantics must be confirmed for each replicated object.

## Security and ownership

Only attributes approved for Salesforce consumption should be activated. RNA remains authoritative for customer relationship status. Salesforce users may consume that status for sales context but must not update it as if Salesforce owned the banking relationship. Apply least-privilege Snowflake grants and destination field-level access controls before any live activation.
