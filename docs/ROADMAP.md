# Roadmap

## 0.1
- [x] Sources for the master, crossref and redirect tables of the fita export
- [x] `fita_master_id` and `fita_source_ids` macros, following redirects
- [x] `dim_customer`
- [x] DuckDB integration tests on the export of the fita demo, Parquet read in place

## Next
- [ ] `dim_supplier` and other domains, once fita has more than one in its demo
- [ ] `as_of` support for point in time joins
- [ ] PostgreSQL, Snowflake and BigQuery in CI
