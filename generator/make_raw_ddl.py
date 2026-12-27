import csv
import glob
import os
import sys
 
root = sys.argv[1] if len(sys.argv) > 1 else "data/raw"
ddl, repair = [], []
for t in sorted(os.listdir(root)):
    files = sorted(glob.glob(f"{root}/{t}/load_date=*/*.csv"))
    with open(files[0]) as fh:
        cols = next(csv.reader(fh))
    body = ",\n".join(f"    {c} STRING" for c in cols)
    ddl.append(
        f"CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.{t} (\n{body}\n)\n"
        "PARTITIONED BY (load_date STRING)\n"
        "ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'\n"
        "WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='\"')\n"
        "STORED AS TEXTFILE\n"
        f"LOCATION 'file:///data/raw/{t}'\n"
        "TBLPROPERTIES ('skip.header.line.count'='1');\n"
    )
    repair.append(f"MSCK REPAIR TABLE uni_raw.{t};")
os.makedirs("sql/10_raw", exist_ok=True)
open("sql/10_raw/10_raw_tables.hql", "w").write("\n".join(ddl))
open("sql/10_raw/11_raw_partitions.hql", "w").write("\n".join(repair) + "\n")
print(len(ddl), "tables written")
