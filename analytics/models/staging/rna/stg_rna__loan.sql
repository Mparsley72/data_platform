with source as (

    select * from {{ source('rna', 'loan') }}

),

renamed as (

    select
        account_id::varchar as account_id,
        dealer_org_id::varchar as dealer_org_id,
        original_principal::number(18, 2) as original_principal,
        current_principal::number(18, 2) as current_principal,
        interest_rate::number(9, 6) as interest_rate,
        origination_date::date as origination_date,
        maturity_date::date as maturity_date,
        next_due_date::date as next_due_date,
        past_due_amount::number(18, 2) as past_due_amount,
        coalesce(is_non_accrual, false)::boolean as is_non_accrual,
        charge_off_date::date as charge_off_date,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        coalesce(is_deleted, false)::boolean as is_source_deleted,
        {{ fivetran_is_deleted() }} as is_fivetran_deleted,
        (is_source_deleted or is_fivetran_deleted) as is_deleted,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at

    from source

)

select * from renamed
