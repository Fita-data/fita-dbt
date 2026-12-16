-- Covers records of one and of two sources, records whose golden record
-- took in another one, an unknown id and an unknown source.
select *
from {{ ref('check_fita_master_id') }}
where master_id is distinct from expected_master_id
