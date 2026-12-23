with source as (

    select * from {{ source('rna', 'account_transaction') }}

),

renamed as (

    select
        transaction_id::varchar as transaction_id,
        account_id::varchar as account_id,
        upper(transaction_type_code)::varchar as transaction_type_code,
        upper(debit_credit_code)::varchar as debit_credit_code,
        amount::number(18, 2) as amount,
        upper(channel_code)::varchar as channel_code,
        effective_date::date as effective_date,
        posted_at::timestamp_ntz as posted_at,
        reversal_of_transaction_id::varchar as reversal_of_transaction_id,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_source_deleted,
        {{ fivetran_is_deleted() }} as is_fivetran_deleted,
        (is_source_deleted or is_fivetran_deleted) as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
