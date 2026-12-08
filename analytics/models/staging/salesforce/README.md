# Salesforce source contract

This directory contains a representative Salesforce contract and staging models for Account, Contact, and Opportunity.

## Assumptions to validate

- The raw schema is named `salesforce` and is populated by a Fivetran Salesforce connector.
- The three source tables expose the fields declared in `src_salesforce.yml`.
- Fivetran metadata columns `_fivetran_deleted` and `_fivetran_synced` are available.
- Salesforce multi-currency behavior is represented by `CurrencyIsoCode` when enabled. Amounts are never summed across currencies without an explicit FX conversion policy.
- This is a logical source contract, not evidence that a connector, destination, or raw schema exists.

## Deletion handling

Staging retains soft-deleted rows and normalizes the deletion flag. Current-state intermediate and curated models explicitly filter deleted records. If historical deletion analysis or SCD Type 2 reconstruction is required, add a snapshot or event-history model before discarding prior states; a current-state Fivetran table alone may not retain every historical version.

## Scope

Account, Contact, and Opportunity are the initial example objects only. Add further objects after documenting their purpose, required fields, grain, and downstream consumers. Confirm field availability and Salesforce org settings before treating this contract as authoritative.
