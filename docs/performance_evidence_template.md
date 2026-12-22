# Performance evidence template

The source script contains EXPLAIN ANALYZE statements but no captured plans or verified timings. The `92,073 ms` comment is not measurement evidence on its own.

Record MySQL/MariaDB product and version, hardware, table counts, dataset snapshot, index state, buffer/cache conditions and exact query text. Repeat runs consistently and keep before/after SQL identical when testing an index. Test query rewrites as a separate experiment.

| Query | Optimization | Before: actual ms | Before: rows examined | Before: key / plan | After: actual ms | After: rows examined | After: key / plan | Storage / write cost | Interpretation |
|---|---|---:|---:|---|---:|---:|---|---|---|
| Active incorporations grouped by town | `idx_status_incorp` | Pending | Pending | Pending | Pending | Pending | Pending | Pending | |
| Active overdue confirmation statements | Compliance index candidate | Pending | Pending | Pending | Pending | Pending | Pending | Pending | |
| Third heavy query from Task 4 | Pending | Pending | Pending | Pending | Pending | Pending | Pending | Pending | |

The supplied partitioned table is not populated. Do not claim partition pruning until you load it and inspect a relevant execution plan.
