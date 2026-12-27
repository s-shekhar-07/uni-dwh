#!/usr/bin/env bash
set -euo pipefail
 
LOAD_DATE=${1:?usage: run_pipeline.sh YYYY-MM-DD}
SALT=${SALT:-change-me-salt}
RUN_ID=$(date +%Y%m%d%H%M%S)
JDBC="jdbc:hive2://localhost:10000/default"
BL="docker exec -i hive4 beeline -u $JDBC -n hive --silent=true \
    -i /sql/00_setup/01_session_settings.hql \
    --hivevar load_date=$LOAD_DATE --hivevar run_id=$RUN_ID --hivevar salt=$SALT"
 
run(){
    local f=$1
    local t0=$(date +%s)
    echo "[$(date +%T)] $f"
    $BL -f /sql/$f
    local secs=$(( $(date +%s) - t0 ))
    $BL -e "INSERT INTO uni_stg.etl_audit SELECT '$RUN_ID', '$f', '$LOAD_DATE', 'SUCCESS', $secs, current_timestamp()"
    echo "    ok in ${secs}s"
}
 
run 00_setup/00_databases.hql
run 10_raw/11_raw_partitions.hql
run 20_staging/20_stg_reference.hql
run 20_staging/21_stg_students.hql
run 30_dwh/30_ddl.hql
run 30_dwh/31_load_static_dims.hql
run 30_dwh/32_load_dims.hql
 
CNT=$($BL --outputformat=csv2 --showHeader=false \
    -e "SELECT COUNT(*) FROM uni_dwh.dim_student WHERE student_key = -1" | tail -1)
if [ "$CNT" = "0" ]; then
    run 30_dwh/35_seed_unknown_student.hql
fi
 
run 30_dwh/33_scd2_student.hql
run 20_staging/22_stg_transactions.hql
run 30_dwh/34_load_facts.hql
run 50_dq/50_dq_checks.hql
 
BAD=$($BL --outputformat=csv2 --showHeader=false \
    -e "SELECT COUNT(*) FROM uni_dwh.dq_results WHERE run_id = '$RUN_ID' AND severity = 'ERROR' AND violations > 0" | tail -1)
if [ "$BAD" != "0" ]; then
    echo "DATA QUALITY FAILED: $BAD error checks have violations (run_id $RUN_ID)"
    exit 1
fi
 
run 40_marts/40_marts.hql
echo "pipeline finished, run_id $RUN_ID"
