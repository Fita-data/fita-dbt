# Integration tests

DuckDB project that installs the package from `../` and tests every model and macro against synthetic seeds.

## Run

```sh
pip install -r ../requirements.txt
dbt deps
dbt seed
dbt build
```

Run `dbt seed` before the first `dbt build`. The package models read the seeds through `source()`, so dbt does not know they depend on them and may build a model before its seed is loaded, which fails on an empty database. CI runs the same steps in this order.

dbt needs a `profiles.yml` with a `fita_dbt_integration_tests` profile of type `duckdb`. It is gitignored; `.github/workflows/ci.yml` shows the one CI writes.
