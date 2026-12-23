# Marts

Data products grouped by the domain that uses them. Marts read curated models by default. Two read an intermediate model directly, and each says why in its SQL:

- `mart_deposits_dormant_accounts` reads the dormancy model, which serves one team.
- `mart_crm_customer_acquisition` reads the identity map, which a curated copy would only repeat.

`mart_customer_relationship_summary` also reads the dormancy model for a single count.

`semantic_` models are Snowflake Semantic Views, which define metrics once for BI tools and Cortex Analyst.
