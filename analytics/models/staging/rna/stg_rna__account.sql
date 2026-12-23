with source as (

    select * from {{ source('rna', 'account') }}

),

renamed as (

    select
        account_id::varchar as account_id,
        account_number::varchar as account_number,
        product_id::varchar as product_id,
        branch_id::varchar as branch_id,
        upper(status)::varchar as account_status,
        upper(currency_code)::varchar as currency_code,
        open_date::date as open_date,
        close_date::date as close_date,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_source_deleted,
        {{ fivetran_is_deleted() }} as is_fivetran_deleted,
        (is_source_deleted or is_fivetran_deleted) as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
