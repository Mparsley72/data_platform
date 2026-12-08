# RNA staging

RNA is modeled as the banking system of record. Source contracts in this
folder are illustrative and must be reconciled to actual extracts before
deployment.

The initial scope includes customer records and a stewarded identity
crosswalk. Customers may represent individuals or organizations. Do not
conflate an RNA customer with an RNA financial account; account and transaction
domains will be added once their source contracts and grains are established.

Retain source deletion and synchronization metadata where available. Confirm
actual deletion semantics and replication metadata before relying on them.
