#!/usr/bin/env bash
set -euo pipefail
# writes a first draft of the data dictionary; add meaning, owner and sensitivity by hand afterwards
OUT=docs/data_dictionary.md
echo "# Data dictionary (draft)" > $OUT
for db in uni_dwh uni_mart; do
    for t in $(./scripts/hq.sh --outputformat=csv2 --showHeader=false -e "SHOW TABLES IN $db"); do
        echo "" >> $OUT
        echo "## $db.$t" >> $OUT
        echo "" >> $OUT
        echo "| column | type |" >> $OUT
        echo "|---|---|" >> $OUT
        ./scripts/hq.sh --outputformat=csv2 --showHeader=false -e "DESCRIBE $db.$t" \
            | awk -F, 'NF>=2 && $1 !~ /^#/ && $1 != "" {print "| "$1" | "$2" |"}' >> $OUT
    done
done
echo "written $OUT"
