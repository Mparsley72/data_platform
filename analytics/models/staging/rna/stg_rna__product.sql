with source as (

    select * from {{ source('rna', 'product') }}

),

renamed as (

    select
        product_id::varchar as product_id,
        upper(product_code)::varchar as product_code,
        product_name::varchar as product_name,
        upper(product_family)::varchar as product_family,
        upper(product_type)::varchar as product_type,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_source_deleted,
        {{ fivetran_is_deleted() }} as is_fivetran_deleted,
        (is_source_deleted or is_fivetran_deleted) as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
