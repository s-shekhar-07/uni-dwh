# ADR 001: Use Apache Hive 4.x as the Data Warehouse Engine

## Status
Accepted

## Context
The university stores student records, enrollments, assessments, and attendance across four separate operational systems. Analytical reporting requires batch processing over millions of historical rows (up to ~11M attendance records at standard scale), enforcing schema-on-read for messy raw CSV extracts, tracking historical student changes (SCD Type 2), and serving fast aggregated queries to dashboards.

## Decision
Use **Apache Hive 4.x** running in Docker with **ORC** columnar storage, **term-based partitioning**, and **ACID transactional tables** (for `dim_student`).

## Why Hive Fits This Workload
1. **Batch OLAP design:** Hive is purpose-built for large-scale batch ETL and analytical aggregations rather than high-frequency single-row OLTP updates.
2. **Schema-on-read for raw ingestion:** External tables over raw CSV folders (`OpenCSVSerde`) let us ingest dirty data untouched and isolate typing/cleaning inside the staging layer.
3. **Columnar & partitioned performance:** Storing facts as ORC partitioned by `term_key` enables column pruning, compression, vectorized execution, and partition pruning.
4. **Native SCD Type 2 support:** Hive 4.x ACID transactional tables support SQL `MERGE`, allowing idempotent slowly changing dimension updates in a single statement.
5. **SQL accessibility:** Standard HiveQL makes pipelines, data quality checks, and analytical queries readable, version-controllable, and easy to audit.

## Consequences & Trade-offs
- **Pros:** Scales cleanly from dev (1,500 students) to standard scale (20,000+ students), mirrors enterprise Hadoop/lakehouse architectures, and keeps ETL declarative in SQL.
- **Cons:** Higher query startup latency than an in-memory OLTP database, requires careful memory tuning in Docker (6–8 GB RAM), and a single-container setup does not replicate multi-node HDFS fault tolerance or Ranger/Kerberos security.
