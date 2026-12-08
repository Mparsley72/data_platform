# Salesforce staging

Add one staging model and one properties YAML file per enabled Salesforce object. Source declarations must reflect the actual Fivetran destination schema and enabled objects; do not assume every Salesforce object or field is replicated.

Expected initial candidates include Account, Contact, Lead, and Opportunity, subject to connector configuration.