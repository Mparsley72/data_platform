with source as (

    select * from {{ source('rna', 'account_party_role') }}

),

renamed as (

    select
        account_party_role_id::varchar as account_party_role_id,
        account_id::varchar as account_id,
        upper(party_type)::varchar as party_type,
        party_id::varchar as party_id,
        upper(role_code)::varchar as role_code,
        effective_from::timestamp_ntz as effective_from,
        effective_to::timestamp_ntz as effective_to,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_source_deleted,
        {{ fivetran_is_deleted() }} as is_fivetran_deleted,
        (is_source_deleted or is_fivetran_deleted) as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
