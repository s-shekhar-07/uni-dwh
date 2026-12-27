# University-Wide Student Academic Performance Data Warehouse

A Hive-based data warehouse that consolidates student academic performance, attendance and
course-outcome data, with dashboards on top of the mart outputs.

## Quick start
1. Install Docker Desktop (6 to 8 GB memory), Python 3.10+, Git.
2. `python3 -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt`
3. `python3 generator/gen_university_data.py --students 2000 --out data/raw`
4. `docker compose up -d` (wait 1 to 2 minutes for HiveServer2)
5. `python3 generator/make_raw_ddl.py data/raw`
6. `SALT='your-secret' ./scripts/run_pipeline.sh 2025-06-30` then `./scripts/run_pipeline.sh 2025-12-31`
7. `./scripts/export_marts.sh && streamlit run dashboards/app.py`

## Layers
landing (CSV) -> uni_raw (external, STRING) -> uni_stg (clean, typed) -> uni_dwh (star schema, ORC)
-> uni_mart (aggregates) -> dashboards

Fill in the remaining README sections as described in the build runbook (Step 53).
