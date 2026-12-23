-- Two approved mappings for one source record must not cover the same moment,
-- in any period. Point-in-time joins would return both.
with mappings as (

    select
        source_system,
        source_record_type,
        source_record_id,
        effective_from,
        lead(effective_from) over (
            partition by source_system, source_record_type, source_record_id
            order by effective_from
        ) as next_effective_from,
        effective_to

    from {{ ref('map_party_source_identity') }}

)

select *

from mappings

where next_effective_from is not null
    and (effective_to is null or effective_to > next_effective_from)
