-- Covers an active id, a retired id that redirects and an unknown id.
with actual as (

    select lookup_id, master_id, source, source_id
    from {{ ref('check_fita_source_ids') }}

),

expected as (

    select lookup_id, master_id, source, source_id
    from {{ ref('expected_source_ids') }}

),

missing as (

    select 'missing' as problem, * from (select * from expected except all select * from actual)

),

unexpected as (

    select 'unexpected' as problem, * from (select * from actual except all select * from expected)

)

select * from missing
union all
select * from unexpected
