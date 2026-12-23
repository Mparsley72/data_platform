with source as (

    select * from {{ source('salesforce', 'contact') }}

),

renamed as (

    select
        id::varchar as contact_id,
        account_id::varchar as account_id,
        first_name::varchar as first_name,
        last_name::varchar as last_name,
        email::varchar as email,
        title::varchar as job_title,
        created_date::timestamp_ntz as created_at,
        last_modified_date::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
