with source as (

    select * from {{ source('rna', 'branch') }}

),

renamed as (

    select
        branch_id::varchar as branch_id,
        upper(branch_code)::varchar as branch_code,
        branch_name::varchar as branch_name,
        city::varchar as city,
        upper(state_code)::varchar as state_code,
        region_name::varchar as region_name,
        open_date::date as open_date,
        close_date::date as close_date,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_source_deleted,
        {{ fivetran_is_deleted() }} as is_fivetran_deleted,
        (is_source_deleted or is_fivetran_deleted) as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
