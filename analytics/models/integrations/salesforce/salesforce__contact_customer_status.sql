with contact_mappings as (

    select
        source_record_id as salesforce_contact_id,
        rna_customer_id,
        party_id,
        match_method

    from {{ ref('map_party_source_identity') }}

    where source_system = 'SALESFORCE'
        and source_record_type = 'CONTACT'
        and rna_customer_id is not null
        and {{ is_effective() }}

)

select
    contacts.contact_id as salesforce_contact_id,
    contact_mappings.rna_customer_id,
    contact_mappings.party_id,
    customers.customer_status as rna_customer_status,
    contact_mappings.match_method as identity_match_method

from {{ ref('stg_salesforce__contact') }} as contacts
inner join contact_mappings
    on contacts.contact_id = contact_mappings.salesforce_contact_id
inner join {{ ref('dim_customers') }} as customers
    on contact_mappings.rna_customer_id = customers.customer_id

where not contacts.is_deleted
    -- A Contact is a person. A mapping to an organization is a stewardship error.
    and customers.customer_type = 'PERSON'
