{{ configure_dynamic_table('30 minutes') }}

-- Deactivated and deleted users stay in the dimension so historical records
-- keep a resolvable owner.
select
    user_id,
    user_name,
    job_title,
    department,
    is_active and not is_deleted as is_active

from {{ ref('stg_salesforce__user') }}
