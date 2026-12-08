# Data marts

Organize marts by consuming business domain (for example deposits, lending, customer, and finance). Treat each mart as a governed distribution contract with ownership, grain, intended consumers, stable schema expectations, and appropriate Snowflake access controls.

Marts should normally consume curated models. A direct intermediate dependency is allowed when it is the practical design choice; document the reason and preserve dbt lineage with `ref()`. Do not add a curated model solely to satisfy a folder rule.