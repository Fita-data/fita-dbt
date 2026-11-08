{#
    Golden record id for a source id.

    domain         Fita domain, for example 'customers'.
    source_system  SQL expression with the source system, a quoted literal like
                   "'billing'" or a column.
    id_column      SQL expression with the id in that source system.

    Uses only current crossref rows and follows master_redirect, which Fita
    exports flattened, so a retired id is replaced by the one in use. Returns
    null when the source id is unknown.
#}
{% macro fita_master_id(domain, source_system, id_column) %}
(
    select coalesce(fita_redirect.new_master_id, fita_crossref.master_id)
    from {{ source('fita', domain ~ '_crossref') }} as fita_crossref
    left join {{ source('fita', 'master_redirect') }} as fita_redirect
        on fita_redirect.old_master_id = fita_crossref.master_id
    where fita_crossref.valid_to is null
        and fita_crossref.source = {{ source_system }}
        and fita_crossref.source_id = {{ id_column }}
)
{% endmacro %}
