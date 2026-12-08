with source as (

    select * from {{ source('salesforce', 'contact') }}

),

renamed as (

    select
        id::varchar as contact_id,
        accountid::varchar as account_id,
        firstname::varchar as first_name,
        lastname::varchar as last_name,
        email::varchar as email,
        title::varchar as job_title,
        createddate::timestamp_ntz as created_at,
        lastmodifieddate::timestamp_ntz as updated_at,
        coalesce(_fivetran_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
