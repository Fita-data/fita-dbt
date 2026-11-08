with lookups as (

    select distinct lookup_id from {{ ref('expected_source_ids') }}

)

select
    lookups.lookup_id,
    source_ids.master_id,
    source_ids.source,
    source_ids.source_id
from lookups
{{ fita_dbt.fita_source_ids('customers', 'lookups.lookup_id', alias='source_ids') }}
