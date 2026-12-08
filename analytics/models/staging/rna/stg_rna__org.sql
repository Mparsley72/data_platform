with source as (

    select * from {{ source('rna', 'org') }}

),

renamed as (

    select
        org_id::varchar as org_id,
        legal_name::varchar as legal_name,
        doing_business_as_name::varchar as doing_business_as_name,
        org_type::varchar as org_type,
        email_address::varchar as email_address,
        phone_number::varchar as phone_number,
        upper(status)::varchar as status,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_deleted,
        coalesce(_fivetran_deleted, false)::boolean as fivetran_is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
