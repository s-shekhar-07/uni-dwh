import glob
import sys
import pandas as pd

root = sys.argv[1] if len(sys.argv) > 1 else "data/raw"
max_load = sys.argv[2] if len(sys.argv) > 2 else "9999-12-31"


def read(t):
    files = sorted(f for f in glob.glob(f"{root}/{t}/load_date=*/*.csv")
                   if f.split("load_date=")[1].split("/")[0] <= max_load)
    return pd.concat([pd.read_csv(f, dtype=str, keep_default_na=False) for f in files])


enr = read("reg_enrollments").drop_duplicates("enrollment_id")
gr = read("reg_grades")
gr["gp"] = gr.grade_points.astype(int)
print("enrollments       :", len(enr))
print("graded            :", len(gr))
print("pass rate percent :", round(100 * (gr.gp > 0).mean(), 2))
