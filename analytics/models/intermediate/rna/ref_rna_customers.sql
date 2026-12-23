with current_person_snapshots as (

    select person_history.*

    from {{ ref('snap_rna__person') }} as person_history

    where {{ current_record('person_history') }}

),

current_org_snapshots as (

    select org_history.*

    from {{ ref('snap_rna__org') }} as org_history

    where {{ current_record('org_history') }}

),

person_customers as (

    select
        'PERSON:' || person_id as rna_customer_id,
        'PERSON' as source_record_type,
        person_id as source_record_id,
        'PERSON' as customer_type,
        status as customer_status,
        nullif(
            trim(
                coalesce(first_name, '') || ' '
                || coalesce(middle_name || ' ', '')
                || coalesce(last_name, '')
            ),
            ''
        ) as legal_name,
        coalesce(
            nullif(trim(preferred_name), ''),
            nullif(
                trim(
                    coalesce(first_name, '') || ' '
                    || coalesce(middle_name || ' ', '')
                    || coalesce(last_name, '')
                ),
                ''
            )
        ) as display_name,
        created_at,
        updated_at

    from current_person_snapshots

    where not is_deleted

),

organization_customers as (

    select
        'ORG:' || org_id as rna_customer_id,
        'ORG' as source_record_type,
        org_id as source_record_id,
        'ORGANIZATION' as customer_type,
        status as customer_status,
        legal_name,
        coalesce(nullif(trim(doing_business_as_name), ''), legal_name) as display_name,
        created_at,
        updated_at

    from current_org_snapshots

    where not is_deleted

)

select * from person_customers

union all

select * from organization_customers
