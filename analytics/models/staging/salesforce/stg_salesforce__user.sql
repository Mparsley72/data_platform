with source as (

    select * from {{ source('salesforce', 'user') }}

),

renamed as (

    select
        id::varchar as user_id,
        name::varchar as user_name,
        title::varchar as job_title,
        department::varchar as department,
        coalesce(is_active, false)::boolean as is_active,
        {{ fivetran_is_deleted() }} as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
