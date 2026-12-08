# RNA staging

RNA is modeled as the banking system of record. Source contracts in this
folder are illustrative and must be reconciled to actual extracts before
deployment.

RNA's source party entities are separate:

- PERSON represents natural persons.
- ORG represents organizations.

The source layer does not invent a native customer table. The intermediate
model ref_rna_customers combines the two entities into a common customer
reference using namespaced identifiers. Customer relationships must remain
distinct from RNA financial accounts, which are a separate domain.

Retain source deletion and synchronization metadata where available. Confirm
actual deletion semantics, status meaning, and whether every non-deleted
PERSON and ORG row qualifies as a customer before relying on this reference.
