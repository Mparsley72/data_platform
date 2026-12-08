with source as (

    select * from {{ source('rna', 'customer') }}

),

renamed as (

    select
        customer_id::varchar as customer_id,
        upper(customer_type)::varchar as customer_type,
        upper(customer_status)::varchar as customer_status,
        legal_name::varchar as legal_name,
        display_name::varchar as display_name,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_deleted,
        coalesce(_fivetran_deleted, false)::boolean as fivetran_is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
