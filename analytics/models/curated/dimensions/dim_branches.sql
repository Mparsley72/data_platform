select
    branch_id,
    branch_code,
    branch_name,
    city,
    state_code,
    region_name,
    open_date,
    close_date,
    close_date is null as is_open

from {{ ref('stg_rna__branch') }}
where not is_deleted
