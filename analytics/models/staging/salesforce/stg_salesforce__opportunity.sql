with source as (

    select * from {{ source('salesforce', 'opportunity') }}

),

renamed as (

    select
        id::varchar as opportunity_id,
        account_id::varchar as account_id,
        name::varchar as opportunity_name,
        stage_name::varchar as opportunity_stage,
        amount::number(18, 2) as amount,
        currency_iso_code::varchar as currency_code,
        probability::number(5, 2) as probability_pct,
        close_date::date as close_date,
        coalesce(is_closed, false)::boolean as is_closed,
        coalesce(is_won, false)::boolean as is_won,
        owner_id::varchar as owner_id,
        created_date::timestamp_ntz as created_at,
        last_modified_date::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
