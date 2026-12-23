select
    source_system,
    source_record_type,
    source_record_id

from {{ ref('map_party_source_identity') }}

where {{ is_effective() }}

group by
    source_system,
    source_record_type,
    source_record_id

having count(*) > 1
