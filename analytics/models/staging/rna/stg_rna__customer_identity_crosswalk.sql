with source as (

    select * from {{ source('rna', 'customer_identity_crosswalk') }}

),

renamed as (

    select
        upper(source_system)::varchar as source_system,
        upper(source_record_type)::varchar as source_record_type,
        source_record_id::varchar as source_record_id,
        rna_customer_id::varchar as rna_customer_id,
        party_id::varchar as party_id,
        upper(match_method)::varchar as match_method,
        upper(match_status)::varchar as match_status,
        effective_from::timestamp_ntz as effective_from,
        effective_to::timestamp_ntz as effective_to,
        reviewed_by::varchar as reviewed_by,
        coalesce(_fivetran_deleted, false)::boolean as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
