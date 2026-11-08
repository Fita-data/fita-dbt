{#
    Every source id behind a golden record, as a left join.

    domain            Fita domain, for example 'customers'.
    master_id_column  SQL expression with the golden record id to look up. It
                      may be a retired id, it is matched through master_redirect.
    alias             Name of the joined relation, change it to join twice.

    Put it after a from clause. It adds one row per current source id and
    exposes alias.master_id (the id in use), alias.source and alias.source_id.
#}
{% macro fita_source_ids(domain, master_id_column, alias='fita_source_ids') %}
left join (

    with current_crossref as (

        select
            fita_crossref.source,
            fita_crossref.source_id,
            coalesce(fita_redirect.new_master_id, fita_crossref.master_id) as master_id
        from {{ source('fita', domain ~ '_crossref') }} as fita_crossref
        left join {{ source('fita', 'master_redirect') }} as fita_redirect
            on fita_redirect.old_master_id = fita_crossref.master_id
        where fita_crossref.valid_to is null

    ),

    lookup_ids as (

        select
            master_id as lookup_id,
            master_id,
            source,
            source_id
        from current_crossref

        union all

        select
            fita_redirect.old_master_id as lookup_id,
            current_crossref.master_id,
            current_crossref.source,
            current_crossref.source_id
        from current_crossref
        inner join {{ source('fita', 'master_redirect') }} as fita_redirect
            on fita_redirect.new_master_id = current_crossref.master_id

    )

    select * from lookup_ids

) as {{ alias }}
    on {{ alias }}.lookup_id = {{ master_id_column }}
{% endmacro %}
