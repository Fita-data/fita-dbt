-- Covers current rows, an expired row, a retired id that redirects and unknown ids.
select *
from {{ ref('check_fita_master_id') }}
where master_id is distinct from expected_master_id
