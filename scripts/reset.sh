#!/usr/bin/env bash
set -euo pipefail
# drops every warehouse database so you can rebuild from scratch (raw files stay on disk)
for db in uni_mart uni_dwh uni_stg uni_raw uni_perf; do
    ./scripts/hq.sh -e "DROP DATABASE IF EXISTS $db CASCADE"
done
echo "databases dropped; rerun the raw setup and the pipeline"
