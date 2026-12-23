{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='transaction_id',
        cluster_by=['effective_date'],
        on_schema_change='append_new_columns',
        post_hook="{{ delete_source_deleted_rows(ref('stg_rna__account_transaction'), 'transaction_id') }}"
    )
}}

select
    transaction_id,
    account_id,
    transaction_type_code,
    transaction_category,
    channel_code,
    amount,
    signed_amount,
    is_customer_initiated,
    is_reversal,
    is_reversed,
    effective_date,
    posted_at,
    last_changed_at

from {{ ref('tr_account_transaction_classify') }}

{% if is_incremental() %}
-- Inclusive on purpose: rows from one sync can share a timestamp, and the merge
-- makes reprocessing the boundary harmless. The fallback covers a table that
-- exists but is empty, which is how CI creates it.
where last_changed_at >= (
        select coalesce(max(last_changed_at), '1900-01-01'::timestamp_ntz)
        from {{ this }}
    )
{% endif %}
