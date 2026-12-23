with source as (

    select * from {{ source('salesforce', 'opportunity_history') }}

),

renamed as (

    select
        id::varchar as opportunity_history_id,
        opportunity_id::varchar as opportunity_id,
        stage_name::varchar as opportunity_stage,
        amount::number(18, 2) as amount,
        probability::number(5, 2) as probability_pct,
        close_date::date as close_date,
        created_date::timestamp_ntz as changed_at,
        coalesce(is_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
