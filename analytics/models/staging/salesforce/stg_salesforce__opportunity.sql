with source as (

    select * from {{ source('salesforce', 'opportunity') }}

),

renamed as (

    select
        id::varchar as opportunity_id,
        accountid::varchar as account_id,
        name::varchar as opportunity_name,
        stagename::varchar as opportunity_stage,
        amount::number(18, 2) as amount,
        currencyisocode::varchar as currency_code,
        probability::number(5, 2) as probability_pct,
        closedate::date as close_date,
        coalesce(isclosed, false)::boolean as is_closed,
        coalesce(iswon, false)::boolean as is_won,
        ownerid::varchar as owner_id,
        createddate::timestamp_ntz as created_at,
        lastmodifieddate::timestamp_ntz as updated_at,
        coalesce(_fivetran_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
