select
    source_system,
    source_record_type,
    source_record_id

from {{ ref('map_party_source_identity') }}

where current_timestamp() >= effective_from
  and (effective_to is null or current_timestamp() < effective_to)

group by
    source_system,
    source_record_type,
    source_record_id

having count(*) > 1
