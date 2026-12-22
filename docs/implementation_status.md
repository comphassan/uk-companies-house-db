# Project implementation and evidence status

| CCP area | In supplied SQL | Still needed for complete evidence |
|---|---|---|
| Data profiling | Count, selected sparsity, max lengths, duplicate IDs, status and date range queries | Actual outputs, broader data dictionary and field-level profile |
| Schema design | Four-table production design, keys, selected checks, address denormalization | Functional-dependency narrative and confirm schema against execution |
| ETL | Trim, NULL conversion, date parsing, SIC parsing, count query | Actual transformation counts, full row reconciliation, load SIC slot 4 and prior-name slots 2–10 or justify exclusions |
| Advanced SQL | Eight views and three business-query patterns; joins and aggregations | At least ten documented non-trivial queries and the brief’s window/CTE/rollup techniques |
| Performance | Index candidates, partitioned table DDL and EXPLAIN statements | Enable/compare techniques and capture plans and measured outcomes; partition table currently unpopulated |
| Integrity | Status audit trigger and overdue stored procedure | Execution evidence and transaction/concurrency demonstration |
| EDA | Eight analytic views suitable for charts | Eight charts with findings and an additional data-quality chart |
| Ethics / provenance | Some limitations discussed in the report | Exact source, download date, applicable licence/terms and group details |
