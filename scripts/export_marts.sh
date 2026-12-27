#!/usr/bin/env bash
set -euo pipefail
mkdir -p exports
HQ="$(cd "$(dirname "$0")" && pwd)/hq.sh"
for t in dept_term_performance course_difficulty student_risk attendance_vs_grade cohort_progression; do
    "$HQ" --outputformat=csv2 -e "SELECT * FROM uni_mart.$t" > "exports/$t.csv"
    echo "exported $t: $(($(wc -l < "exports/$t.csv") - 1)) rows"
done
