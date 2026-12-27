#!/usr/bin/env bash
# run beeline against the Hive container with the session settings loaded
# examples:
#   ./scripts/hq.sh -e "SHOW DATABASES"
#   ./scripts/hq.sh --hivevar load_date=2025-06-30 -f /sql/20_staging/21_stg_students.hql
exec docker exec -i hive4 beeline -u jdbc:hive2://localhost:10000/default -n hive \
    --silent=true -i /sql/00_setup/01_session_settings.hql "$@"
