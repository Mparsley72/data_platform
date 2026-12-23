with source as (

    select * from {{ source('salesforce', 'account') }}

),

renamed as (

    select
        id::varchar as account_id,
        name::varchar as account_name,
        parent_id::varchar as parent_account_id,
        type::varchar as account_type,
        industry::varchar as industry,
        owner_id::varchar as owner_id,
        created_date::timestamp_ntz as created_at,
        last_modified_date::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
