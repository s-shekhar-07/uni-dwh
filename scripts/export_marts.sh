#!/usr/bin/env bash
set -euo pipefail
mkdir -p exports
for t in dept_term_performance course_difficulty student_risk attendance_vs_grade cohort_progression; do
    docker exec -i hive4 beeline -u jdbc:hive2://localhost:10000/default -n hive \
        --silent=true --outputformat=csv2 -i /sql/00_setup/01_session_settings.hql \
        -e "SELECT * FROM uni_mart.$t" > exports/$t.csv
    echo "exported $t: $(($(wc -l < exports/$t.csv) - 1)) rows"
done
