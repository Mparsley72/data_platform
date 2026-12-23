with approved_mappings as (

    select
        source_system,
        source_record_type,
        source_record_id,
        rna_customer_id,
        party_id,
        match_method,
        match_status,
        effective_from,
        effective_to,
        reviewed_by

    from {{ ref('stg_rna__customer_identity_crosswalk') }}

    where not is_deleted
        and match_status = 'APPROVED'

)

select
    source_system,
    source_record_type,
    source_record_id,
    rna_customer_id,
    party_id,
    match_method,
    match_status,
    effective_from,
    effective_to,
    reviewed_by

from approved_mappings
