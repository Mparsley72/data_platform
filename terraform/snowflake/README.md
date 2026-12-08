# Snowflake Terraform

Own Snowflake databases, schemas, warehouses, roles, grants, and related platform resources here. The agreed logical environments are development, stage, CI, and production; confirm account/database naming and role boundaries before writing deployable resources.

Keep provider credentials external. Use separate state per environment. The initial warehouse policy is small by default with medium model-level exceptions configured in dbt.