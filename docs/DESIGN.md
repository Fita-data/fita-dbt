# Design

## What fita exports

`fita export --format dbt` writes, as Parquet files, and as CSV with `--csv`:

- `<domain>_master`: one row per golden record in use, with `master_id`, one column per attribute and per derived part (`legal_name_core`, `tax_id_kind`, …), `member_count` and `updated_at`.
- `<domain>_crossref`: `source`, `source_id`, `master_id`, `valid_from`, `valid_to`. Current rows have no `valid_to`.
- `master_redirect`: `old_master_id`, `new_master_id` and `redirected_at` for retired ids. `new_master_id` is always an id in use: fita flattens chains.

The package reads them from the schema in `var('fita_schema')`. A DuckDB project can read the Parquet files in place by overriding the `fita` source with `meta.external_location`.

## Rules for this package

- Works on DuckDB, PostgreSQL, Snowflake and BigQuery. Use `dbt.` cross database macros and `adapter.dispatch` when syntax differs.
- Macros resolve redirects so a join never points to a retired id.
- Only current crossref rows by default (`valid_to is null`). An optional `as_of` argument joins at a point in time.
- No hard coded schema. Everything goes through `var('fita_schema')`.
- Every model and macro has a test in `integration_tests/` running on DuckDB with synthetic seeds.

## Style

- Lowercase SQL, leading commas off, CTEs named after what they hold.
- sqlfluff with the dbt templater.
