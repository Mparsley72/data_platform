{#-
    A table, so the current_timestamp() filter runs once per build and the
    curated models downstream read a stable set of relationships.
-#}
{{ config(materialized='table') }}

with active_roles as (

    select
        account_party_role_id,
        account_id,
        party_type || ':' || party_id as rna_customer_id,
        role_code,
        effective_from

    from {{ ref('stg_rna__account_party_role') }}

    where not is_deleted
        and {{ is_effective() }}

),

ranked_roles as (

    select
        *,
        role_code in ('PRIMARY', 'JOINT') as is_owner,
        row_number() over (
            partition by account_id
            order by
                decode(role_code, 'PRIMARY', 1, 'JOINT', 2, 3),
                effective_from,
                account_party_role_id
        ) as role_rank

    from active_roles

    -- Re-entered roles can leave two active rows for the same relationship.
    qualify row_number() over (
            partition by account_id, rna_customer_id, role_code
            order by effective_from, account_party_role_id
        ) = 1

)

select
    account_id,
    rna_customer_id,
    role_code,
    is_owner,
    is_owner and role_rank = 1 as is_primary_owner,
    effective_from

from ranked_roles
