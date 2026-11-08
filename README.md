# fita-dbt

A dbt package to use the [Fita](https://github.com/Fita-data/fita) golden record in your own models.

Fita publishes golden records and a crossref table (source system, source id, golden record id) as views in a `fita_export` schema or as Parquet files. This package declares them as dbt sources and gives you macros to join any table with its golden record.

## Install

```yaml
# packages.yml
packages:
  - git: "https://github.com/Fita-data/fita-dbt"
    revision: v0.1.0
```

```yaml
# dbt_project.yml
vars:
  fita_schema: fita_export
```

## Use

```sql
select
  i.*,
  {{ fita_dbt.fita_master_id('customers', "'billing'", 'i.customer_id') }} as customer_master_id
from {{ ref('stg_invoices') }} i
```

## Layout

```
models/
  sources.yml          fita_export sources
  dim_customer.sql     golden customers ready for BI
  dim_supplier.sql
macros/
  fita_master_id.sql   source id to golden id
  fita_source_ids.sql  golden id to every source id
integration_tests/     DuckDB project with synthetic seeds
docs/
  DESIGN.md
  ROADMAP.md
```

## License

Apache License 2.0.
