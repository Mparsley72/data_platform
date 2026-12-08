with current_customers as (

    select
        rna_customer_id,
        customer_type,
        customer_status,
        legal_name,
        display_name,
        created_at,
        updated_at

    from {{ ref('ref_rna_customers') }}

),

current_party_mapping as (

    select
        rna_customer_id,
        party_id

    from {{ ref('map_party_source_identity') }}

    where source_system = 'RNA'
      and source_record_type in ('PERSON', 'ORG')
      and current_timestamp() >= effective_from
      and (effective_to is null or current_timestamp() < effective_to)

)

select
    customer.rna_customer_id as customer_id,
    coalesce(mapping.party_id, 'RNA:' || customer.rna_customer_id) as party_id,
    customer.customer_type,
    customer.customer_status,
    customer.legal_name,
    customer.display_name,
    customer.created_at,
    customer.updated_at

from current_customers as customer
left join current_party_mapping as mapping
    on customer.rna_customer_id = mapping.rna_customer_id
