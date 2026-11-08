# Design

## What Fita exports

- `fita_export.<domain>_master` one row per active golden record, with `master_id`, `public_id` and one column per attribute.
- `fita_export.<domain>_crossref` with `source`, `source_id`, `master_id`, `valid_from`, `valid_to`.
- `fita_export.master_redirect` with `old_master_id` and `new_master_id` for retired ids.

## Rules for this package

- Works on DuckDB, PostgreSQL, Snowflake and BigQuery. Use `dbt.` cross database macros and `adapter.dispatch` when syntax differs.
- Macros resolve redirects so a join never points to a retired id.
- Only current crossref rows by default (`valid_to is null`). An optional `as_of` argument joins at a point in time.
- No hard coded schema. Everything goes through `var('fita_schema')`.
- Every model and macro has a test in `integration_tests/` running on DuckDB with synthetic seeds.

## Style

- Lowercase SQL, leading commas off, CTEs named after what they hold.
- sqlfluff with the dbt templater.
