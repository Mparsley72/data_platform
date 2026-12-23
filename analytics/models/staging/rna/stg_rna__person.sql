with source as (

    select * from {{ source('rna', 'person') }}

),

renamed as (

    select
        person_id::varchar as person_id,
        first_name::varchar as first_name,
        middle_name::varchar as middle_name,
        last_name::varchar as last_name,
        preferred_name::varchar as preferred_name,
        email_address::varchar as email_address,
        phone_number::varchar as phone_number,
        upper(status)::varchar as status,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_source_deleted,
        {{ fivetran_is_deleted() }} as is_fivetran_deleted,
        (is_source_deleted or is_fivetran_deleted) as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
