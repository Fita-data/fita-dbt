# fita-dbt

[![CI](https://github.com/Fita-data/fita-dbt/actions/workflows/ci.yml/badge.svg)](https://github.com/Fita-data/fita-dbt/actions) [![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE) [![Docs](https://img.shields.io/badge/docs-fita-243554)](https://fita-data.github.io/fita-docs/)

A dbt package to use the golden records of [fita](https://github.com/Fita-data/fita) in your own models.

`fita export --format dbt` writes the result of a domain as three tables: the golden records, a crossref from every source id to its golden record, and the golden record ids that were retired with the id that replaced each one. This package declares them as dbt sources, gives you a `dim_customer` model, and has two macros that follow the redirects, so a join never lands on a retired id.

## Compatibility

| fita-dbt | fita export | dbt |
| --- | --- | --- |
| 0.1 | 0.1 (`customers_master`, `customers_crossref`, `master_redirect`) | 1.8 or later, before 2.0 |

Tested in CI on DuckDB. The SQL is plain enough for PostgreSQL and other warehouses.

## Install

```yaml
# packages.yml
packages:
  - git: "https://github.com/Fita-data/fita-dbt"
    revision: v0.1.0
```

Then `dbt deps`, and tell the package where the tables are.

### DuckDB: read the Parquet files in place

```sh
fita export customers --format dbt --out fita_export
```

Override the package's source in your project, such as in `models/fita.yml`:

```yaml
version: 2

sources:
  - name: fita
    overrides: fita_dbt
    meta:
      external_location: "fita_export/{name}.parquet"
```

### PostgreSQL and other warehouses: load the tables into a schema

```sh
fita export customers --format dbt --out fita_export --csv
```

Load the three CSV files into a schema, such as `fita` (the [dbt guide](https://fita-data.github.io/fita-docs/en/guides/dbt/) has the SQL for PostgreSQL), and name it in `dbt_project.yml`:

```yaml
vars:
  fita_schema: fita
```

## Use

`fita_master_id(domain, source, source_id)` gives the golden record of a source id, or `null` when it is unknown:

```sql
select
    invoices.*,
    {{ fita_dbt.fita_master_id('customers', "'billing'", 'invoices.customer_id') }} as customer_id
from {{ ref('stg_invoices') }} as invoices
```

The source is a SQL expression: a quoted literal such as `"'billing'"`, or a column.

`fita_source_ids(domain, master_id, alias)` goes the other way. Put it after a `from`: it adds one row per source id of a golden record, also for a retired id, and exposes `alias.master_id` (the id in use), `alias.source` and `alias.source_id`:

```sql
select orders.order_id, ids.source, ids.source_id
from {{ ref('stg_orders') }} as orders
{{ fita_dbt.fita_source_ids('customers', 'orders.customer_master_id', alias='ids') }}
```

`dim_customer` is the golden customers, one row per `master_id`, ready for BI.

## Layout

```
models/
  sources.yml          the fita source: customers_master, customers_crossref, master_redirect
  dim_customer.sql     golden customers ready for BI
macros/
  fita_master_id.sql   source id to golden record id
  fita_source_ids.sql  golden record id to every source id
integration_tests/     DuckDB project on the export of the fita demo
docs/
  DESIGN.md
  ROADMAP.md
```

## License

Apache License 2.0.
