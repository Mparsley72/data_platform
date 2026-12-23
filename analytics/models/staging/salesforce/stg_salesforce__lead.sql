with source as (

    select * from {{ source('salesforce', 'lead') }}

),

renamed as (

    select
        id::varchar as lead_id,
        company::varchar as company_name,
        email::varchar as email,
        lead_source::varchar as lead_source,
        status::varchar as lead_status,
        owner_id::varchar as owner_id,
        coalesce(is_converted, false)::boolean as is_converted,
        converted_date::date as converted_date,
        converted_account_id::varchar as converted_account_id,
        converted_contact_id::varchar as converted_contact_id,
        converted_opportunity_id::varchar as converted_opportunity_id,
        created_date::timestamp_ntz as created_at,
        last_modified_date::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
