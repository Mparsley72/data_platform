with source as (

    select * from {{ source('salesforce', 'account') }}

),

renamed as (

    select
        id::varchar as account_id,
        name::varchar as account_name,
        parentid::varchar as parent_account_id,
        type::varchar as account_type,
        industry::varchar as industry,
        ownerid::varchar as owner_id,
        createddate::timestamp_ntz as created_at,
        lastmodifieddate::timestamp_ntz as updated_at,
        coalesce(_fivetran_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
