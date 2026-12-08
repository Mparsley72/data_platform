# Fivetran Terraform

Own the Fivetran destination, Salesforce and Google Analytics 4 connectors, schedules, and connector schema configuration here.

Before creating resources, confirm the destination connection, Fivetran group, connector service configuration, authorization method, and selected schemas/tables. Connector creation and activation/scheduling are distinct operational steps; do not assume a newly created connector is syncing. Keep API credentials in the runtime secret store, never in Terraform source or state committed to Git.