# Integration tests

A DuckDB project that installs the package from `../` and tests every model and macro against the export of the fita demo.

`fita_export/` holds the Parquet files of `fita export --format dbt` for the demo, after one accepted decision that joins two golden records, so `master_redirect` has a row (`cus_00034` now points to `cus_00014`). `models/fita.yml` points the package's `fita` source at them, as a DuckDB project would. The seeds hold what the macros must return for them.

## Run

```sh
pip install -r ../requirements.txt
dbt deps
dbt build
```

dbt needs a `profiles.yml` with a `fita_dbt_integration_tests` profile of type `duckdb`. It is gitignored; `.github/workflows/ci.yml` shows the one CI writes.

## When the export changes

Write the files again with a fita binary, check the seeds still say what fita does, and commit both:

```sh
./make_fixture.sh path/to/fita
dbt build
```
