with expected as (

    select * from {{ ref('expected_master_ids') }}

)

select
    expected.source,
    expected.source_id,
    expected.expected_master_id,
    {{ fita_dbt.fita_master_id('customers', 'expected.source', 'expected.source_id') }} as master_id
from expected
