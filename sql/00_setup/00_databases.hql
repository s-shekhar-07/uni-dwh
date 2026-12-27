CREATE DATABASE IF NOT EXISTS uni_raw;
CREATE DATABASE IF NOT EXISTS uni_stg;
CREATE DATABASE IF NOT EXISTS uni_dwh;
CREATE DATABASE IF NOT EXISTS uni_mart;
 
CREATE TABLE IF NOT EXISTS uni_stg.dq_rejects (
    source_table STRING,
    rule_name STRING,
    record_key STRING,
    rejected_at TIMESTAMP
)
PARTITIONED BY (load_date STRING)
STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_stg.etl_audit (
    run_id STRING,
    step_name STRING,
    load_date STRING,
    status STRING,
    seconds INT,
    logged_at TIMESTAMP
)
STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.dq_results (
    run_id STRING,
    check_name STRING,
    severity STRING,
    violations BIGINT,
    checked_at TIMESTAMP
)
STORED AS ORC;
