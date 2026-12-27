import argparse
import os
import shutil
import numpy as np
import pandas as pd
 
ap = argparse.ArgumentParser()
ap.add_argument("--students", type=int, default=5000)
ap.add_argument("--seed", type=int, default=7)
ap.add_argument("--out", default="data/raw")
args = ap.parse_args()
rng = np.random.default_rng(args.seed)
 
LOAD1, LOAD2 = "2025-06-30", "2025-12-31"
SPLIT = 6
TERMS = [
    ("2022-ODD", "2022-23 Odd", "2022-23", "2022-08-01", "2022-12-15"),
    ("2023-EVEN", "2022-23 Even", "2022-23", "2023-01-10", "2023-05-20"),
    ("2023-ODD", "2023-24 Odd", "2023-24", "2023-08-01", "2023-12-15"),
    ("2024-EVEN", "2023-24 Even", "2023-24", "2024-01-10", "2024-05-20"),
    ("2024-ODD", "2024-25 Odd", "2024-25", "2024-08-01", "2024-12-15"),
    ("2025-EVEN", "2024-25 Even", "2024-25", "2025-01-10", "2025-05-20"),
    ("2025-ODD", "2025-26 Odd", "2025-26", "2025-08-01", "2025-12-15"),
]
NT = len(TERMS)
T_START = np.array([t[3] for t in TERMS], dtype="datetime64[D]")
T_END = np.array([t[4] for t in TERMS], dtype="datetime64[D]")
 
DEPTS = [
    ("CSE", "Computer Science and Engineering", "Engineering"),
    ("ECE", "Electronics and Communication", "Engineering"),
    ("MEC", "Mechanical Engineering", "Engineering"),
    ("CIV", "Civil Engineering", "Engineering"),
    ("MGT", "Management Studies", "Business"),
    ("COM", "Commerce and Finance", "Business"),
    ("PHY", "Physics", "Sciences"),
    ("CHE", "Chemistry", "Sciences"),
    ("MAT", "Mathematics and Statistics", "Sciences"),
    ("ENG", "English and Humanities", "Arts and Humanities"),
    ("PSY", "Psychology", "Arts and Humanities"),
    ("LAW", "School of Law", "Law"),
]
PROGS = [
    ("BTCSE", "B.Tech Computer Science", "CSE", "UG", 4),
    ("BTECE", "B.Tech Electronics", "ECE", "UG", 4),
    ("BTMEC", "B.Tech Mechanical", "MEC", "UG", 4),
    ("BTCIV", "B.Tech Civil", "CIV", "UG", 4),
    ("BBA", "Bachelor of Business Administration", "MGT", "UG", 3),
    ("MBA", "Master of Business Administration", "MGT", "PG", 2),
    ("BCOM", "B.Com", "COM", "UG", 3),
    ("BSPHY", "B.Sc Physics", "PHY", "UG", 3),
    ("BSCHE", "B.Sc Chemistry", "CHE", "UG", 3),
    ("BSMAT", "B.Sc Mathematics", "MAT", "UG", 3),
    ("BAENG", "B.A. English", "ENG", "UG", 3),
    ("BAPSY", "B.A. Psychology", "PSY", "UG", 3),
    ("LLB", "LL.B.", "LAW", "UG", 3),
]
PW = np.array([.22, .09, .06, .05, .10, .07, .10, .05, .04, .06, .05, .05, .06])
PW = PW / PW.sum()
FIRST = ["Aarav", "Vivaan", "Aditya", "Arjun", "Rohan", "Karan", "Ishaan", "Kabir", "Rahul", "Amit",
         "Ananya", "Diya", "Isha", "Kavya", "Meera", "Neha", "Priya", "Riya", "Sneha", "Tanvi",
         "Harpreet", "Gurpreet", "Simran", "Manpreet", "Jaspreet", "Navjot", "Amandeep", "Kiran",
         "Sahil", "Nikhil", "Pooja", "Ritu", "Varun", "Yash", "Zoya", "Farhan", "Aisha", "Dev", "Om", "Tara"]
LAST = ["Sharma", "Verma", "Singh", "Kumar", "Gupta", "Mehta", "Patel", "Reddy", "Nair", "Iyer",
        "Behera", "Das", "Mishra", "Joshi", "Kaur", "Gill", "Sandhu", "Bhatia", "Malhotra", "Khan",
        "Ahmed", "Chopra", "Kapoor", "Saxena", "Pandey", "Yadav", "Rao", "Menon", "Bose", "Sen"]
STATES = ["Punjab", "Haryana", "Delhi", "Uttar Pradesh", "Bihar", "Odisha", "Maharashtra", "Karnataka",
          "Tamil Nadu", "Rajasthan", "West Bengal", "Gujarat"]
DESIG = ["Assistant Professor", "Associate Professor", "Professor", "Lecturer"]
 
ASS_TYPE = np.array(["Quiz 1", "Quiz 2", "Assignment", "Midterm", "Project", "Final Exam"])
ASS_MAX = np.array([10, 10, 20, 50, 50, 100], dtype=float)
ASS_W = np.array([5, 5, 10, 20, 20, 40], dtype=float)
ASS_AT = np.array([.25, .45, .55, .50, .85, 1.0])
 
if os.path.exists(args.out):
    shutil.rmtree(args.out)
seen = set()
 
 
def emit(table, df, load):
    d = os.path.join(args.out, table, "load_date=" + load)
    os.makedirs(d, exist_ok=True)
    f = os.path.join(d, table + ".csv")
    df.to_csv(f, mode="a", header=(table, load) not in seen, index=False)
    seen.add((table, load))
 
 
def dstr(arr):
    return np.asarray(arr).astype("datetime64[D]").astype(str)
 
 
dept_ix = {d[0]: i for i, d in enumerate(DEPTS)}
ND = len(DEPTS)
 
# reference tables
emit("sis_departments", pd.DataFrame(DEPTS, columns=["dept_code", "dept_name", "faculty_name"]), LOAD1)
emit("sis_programs", pd.DataFrame(PROGS, columns=["program_code", "program_name", "dept_code", "degree_level", "duration_years"]), LOAD1)
emit("ref_terms", pd.DataFrame(TERMS, columns=["term_code", "term_name", "academic_year", "start_date", "end_date"]), LOAD1)
 
c_code, c_title, c_dept, c_cred, c_type, c_diff = [], [], [], [], [], []
for d, (dc, dn, _) in enumerate(DEPTS):
    for sem in range(1, 9):
        for k in range(1, 5):
            c_code.append(f"{dc}{sem}0{k}")
            c_title.append(f"{dn} - Semester {sem} Course {k}")
            c_dept.append(d)
            c_type.append("Core")
for d, (dc, dn, _) in enumerate(DEPTS):
    for k in range(1, 7):
        c_code.append(f"{dc}E{k}")
        c_title.append(f"{dn} - Elective {k}")
        c_dept.append(d)
        c_type.append("Elective")
NC = len(c_code)
N_CORE = ND * 32
c_dept = np.array(c_dept)
c_cred = rng.choice([2, 3, 4], NC, p=[.2, .5, .3])
c_diff = rng.normal(0, .6, NC)
emit("erp_courses", pd.DataFrame({
    "course_code": c_code, "course_title": c_title, "dept_code": [DEPTS[d][0] for d in c_dept],
    "credits": c_cred, "course_type": c_type}), LOAD1)
 
INST_PER = 8
inst_dept = np.repeat(np.arange(ND), INST_PER)
emit("erp_instructors", pd.DataFrame({
    "instructor_id": [f"I{i + 1:04d}" for i in range(ND * INST_PER)],
    "full_name": [rng.choice(FIRST) + " " + rng.choice(LAST) for _ in range(ND * INST_PER)],
    "dept_code": [DEPTS[d][0] for d in inst_dept],
    "designation": rng.choice(DESIG, ND * INST_PER),
    "hire_date": dstr(np.datetime64("2005-01-01") + rng.integers(0, 6500, ND * INST_PER))}), LOAD1)
 
# students
n = args.students
cohort = rng.choice([0, 2, 4, 6], n, p=[.22, .26, .28, .24])
pidx = rng.choice(len(PROGS), n, p=PW)
years = np.array([p[4] for p in PROGS])[pidx]
pdept = np.array([dept_ix[p[2]] for p in PROGS])[pidx]
theta = rng.normal(0, 1, n)
att_prop = np.clip(.82 + .05 * theta + rng.normal(0, .08, n), .35, .99)
grad_term = cohort + 2 * years - 1
dropper = rng.random(n) < (.05 + .04 * (theta < -1))
drop_term = np.where(dropper, cohort + (rng.random(n) * (2 * years - 1)).astype(int), 99)
drop_term = np.where(drop_term >= grad_term, 99, drop_term)
 
same = {}
for i, p in enumerate(PROGS):
    same[i] = [j for j, q in enumerate(PROGS) if j != i and q[3] == p[3] and q[4] == p[4]]
switch_to = np.full(n, -1)
can_switch = (cohort <= 4) & (grad_term >= 6) & (drop_term >= 6) & (rng.random(n) < .025)
for i in np.where(can_switch)[0]:
    if same[pidx[i]]:
        switch_to[i] = rng.choice(same[pidx[i]])
suspend = (cohort <= 4) & (grad_term >= 6) & (drop_term >= 6) & (switch_to < 0) & (rng.random(n) < .01)
 
sid = np.array([f"S{int(T_START[c].astype(object).year)}{i + 1:05d}" for i, c in enumerate(cohort)])
gender = rng.choice(["Male", "Female", "Other"], n, p=[.56, .43, .01])
age = np.where(years == 2, 22, 18) + rng.integers(0, 3, n)
dob = T_START[cohort] - (age * 365 + rng.integers(0, 365, n)).astype("timedelta64[D]")
name = np.array([rng.choice(FIRST) + " " + rng.choice(LAST) for _ in range(n)])
schol = rng.choice(["None", "Merit", "Need-based", "Sports"], n, p=[.62, .2, .13, .05])
state = rng.choice(STATES, n)
email = np.array([f"{x.lower()}@uni.example.edu" for x in sid])
adm_year = np.array([int(str(T_START[c])[:4]) for c in cohort])
pcode = np.array([PROGS[i][0] for i in pidx])
 
 
def student_frame(mask, prog_codes, status, upd):
    return pd.DataFrame({
        "student_id": sid[mask], "full_name": name[mask], "gender": gender[mask],
        "dob": dstr(dob[mask]), "admission_year": adm_year[mask], "program_code": prog_codes[mask],
        "scholarship_status": schol[mask], "home_state": state[mask], "status": status[mask],
        "email": email[mask], "last_updated": upd[mask]})
 
 
adm_date = dstr(T_START[cohort])
st1 = np.where(drop_term <= 5, "Dropped", np.where(grad_term <= 4, "Graduated", "Active"))
up1 = np.where(drop_term <= 5, dstr(T_END[np.minimum(drop_term, NT - 1)] + np.timedelta64(10, "D")),
               np.where(grad_term <= 4, dstr(T_END[np.minimum(grad_term, NT - 1)] + np.timedelta64(30, "D")), adm_date))
m1 = cohort <= 4
df1 = student_frame(m1, pcode, st1, up1)
 
p2 = np.where(switch_to >= 0, np.array([p[0] for p in PROGS])[np.maximum(switch_to, 0)], pcode)
st2 = np.where(drop_term == 6, "Dropped", np.where(grad_term == 5, "Graduated",
               np.where(suspend, "Suspended", "Active")))
up2 = np.where(drop_term == 6, "2025-12-20", np.where(grad_term == 5, "2025-07-15",
               np.where(suspend, "2025-11-20", np.where(switch_to >= 0, "2025-08-01", "2025-08-01"))))
chg = (cohort == 6) | (drop_term == 6) | (grad_term == 5) | suspend | (switch_to >= 0)
chg = chg & ~((cohort <= 4) & (drop_term <= 5)) & ~((cohort <= 4) & (grad_term <= 4))
up2 = np.where(cohort == 6, "2025-08-01", up2)
df2 = student_frame(chg, p2, st2, up2)
 
# enrollments
n_el = rng.integers(1, 3, size=(n, NT))
el_pick = rng.integers(0, ND * 6, size=(n, NT, 2))
e_s, e_t, e_c = [], [], []
for i in range(n):
    last = min(grad_term[i], drop_term[i], NT - 1)
    for t in range(cohort[i], last + 1):
        sem = t - cohort[i] + 1
        d = switch_to[i] if (t == 6 and switch_to[i] >= 0) else pidx[i]
        dd = dept_ix[PROGS[d][2]]
        base = dd * 32 + (sem - 1) * 4
        for k in range(4):
            e_s.append(i)
            e_t.append(t)
            e_c.append(base + k)
        for j in range(n_el[i, t]):
            e_s.append(i)
            e_t.append(t)
            e_c.append(N_CORE + el_pick[i, t, j])
E = pd.DataFrame({"s": e_s, "t": e_t, "c": e_c}).drop_duplicates()
E = E.sample(frac=1, random_state=args.seed).reset_index(drop=True)
E["sec"] = E.groupby(["t", "c"]).cumcount() // 60
O = E.groupby(["t", "c", "sec"]).size().reset_index(name="cnt")
O["off"] = np.arange(len(O))
O["inst"] = inst_dept.reshape(ND, INST_PER)[c_dept[O.c.values], rng.integers(0, INST_PER, len(O))]
O["n_sess"] = c_cred[O.c.values] * 9 + rng.integers(-2, 3, len(O))
O["sess0"] = np.cumsum(O.n_sess.values) - O.n_sess.values + 1
E = E.merge(O[["t", "c", "sec", "off"]], on=["t", "c", "sec"]).sort_values(["t", "s", "c"]).reset_index(drop=True)
E["eid"] = np.arange(1, len(E) + 1)
n_off = len(O)
sec_letter = np.array(list("ABCDEFGHIJKLMNOPQRSTUVWXYZ"))
ld = lambda t: LOAD1 if t < SPLIT else LOAD2
 
for t in range(NT):
    Ot = O[O.t == t]
    emit("erp_course_offerings", pd.DataFrame({
        "offering_id": [f"OF{x + 1:06d}" for x in Ot.off], "course_code": [c_code[x] for x in Ot.c],
        "term_code": TERMS[t][0], "section": sec_letter[Ot.sec.values % 26],
        "instructor_id": [f"I{x + 1:04d}" for x in Ot.inst], "capacity": 60}), ld(t))
    ass_rows = []
    span = (T_END[t] - T_START[t]).astype(int)
    for off in Ot.off:
        for j in range(6):
            ass_rows.append((f"AS{off * 6 + j + 1:07d}", f"OF{off + 1:06d}", ASS_TYPE[j], int(ASS_MAX[j]), int(ASS_W[j]),
                             str(T_START[t] + np.timedelta64(int(ASS_AT[j] * span), "D"))))
    emit("lms_assessments", pd.DataFrame(ass_rows, columns=["assessment_id", "offering_id", "assessment_type", "max_marks", "weight_pct", "due_date"]), ld(t))
    srows = []
    for off, ns, s0 in zip(Ot.off, Ot.n_sess, Ot.sess0):
        k = np.arange(ns)
        day = T_START[t] + (k * span // ns).astype("timedelta64[D]")
        wd = (day.astype("datetime64[D]").astype(int) + 3) % 7
        day = day + np.where(wd >= 5, 7 - wd, 0).astype("timedelta64[D]")
        stype = rng.choice(["Lecture", "Tutorial", "Lab"], ns, p=[.75, .15, .10])
        srows.append(pd.DataFrame({"session_id": [f"SE{s0 + x:08d}" for x in k], "offering_id": f"OF{off + 1:06d}",
                                   "session_date": dstr(day), "session_type": stype}))
    emit("att_sessions", pd.concat(srows), ld(t))
 
    Et = E[E.t == t].reset_index(drop=True)
    ne = len(Et)
    off_ix = Et.off.values
    wd_flag = rng.random(ne) < (.02 + .03 * (theta[Et.s.values] < -1))
    n_sess = O.n_sess.values[off_ix]
    n_att = np.where(wd_flag, np.ceil(.4 * n_sess).astype(int), n_sess)
    pe = np.clip(att_prop[Et.s.values] + rng.normal(0, .04, ne), .2, .99)
    tot = int(n_att.sum())
    eidx = np.repeat(np.arange(ne), n_att)
    within = np.arange(tot) - np.repeat(np.cumsum(n_att) - n_att, n_att)
    sess_no = O.sess0.values[off_ix][eidx] + within
    present = rng.random(tot) < pe[eidx]
    u2 = rng.random(tot)
    stat = np.where(present, np.where(u2 < .06, "L", "P"), np.where(u2 < .8, "A", "E"))
    frac = np.bincount(eidx, weights=present.astype(float), minlength=ne) / n_att
    emit("att_records", pd.DataFrame({"session_id": [f"SE{x:08d}" for x in sess_no],
                                      "student_id": sid[Et.s.values][eidx], "status": stat}), ld(t))
 
    z = .9 * theta[Et.s.values] - .5 * c_diff[Et.c.values] + 2.2 * (frac - .8) + rng.normal(0, .55, ne)
    pct = np.clip(62 + 13 * z, 5, 99)
    obt = np.clip(ASS_MAX * (pct[:, None] / 100 + rng.normal(0, .07, (ne, 6))), 0, ASS_MAX).round(1)
    keep = np.arange(6)[None, :] < np.where(wd_flag, 2, 6)[:, None]
    ei, ji = np.nonzero(keep)
    due = np.array([T_START[t] + np.timedelta64(int(ASS_AT[j] * span), "D") for j in range(6)])
    late = np.where(rng.random(len(ei)) < .15, rng.integers(1, 6, len(ei)), -rng.integers(0, 3, len(ei)))
    emit("lms_assessment_scores", pd.DataFrame({
        "assessment_id": [f"AS{o * 6 + j + 1:07d}" for o, j in zip(off_ix[ei], ji)],
        "student_id": sid[Et.s.values][ei], "marks_obtained": obt[ei, ji],
        "submitted_date": dstr(due[ji] + late.astype("timedelta64[D]"))}), ld(t))
 
    final = (obt / ASS_MAX * ASS_W).sum(1).round(1)
    enr_date = T_START[t] - rng.integers(0, 15, ne).astype("timedelta64[D]")
    emit("reg_enrollments", pd.DataFrame({
        "enrollment_id": [f"EN{x:08d}" for x in Et.eid], "student_id": sid[Et.s.values],
        "offering_id": [f"OF{x + 1:06d}" for x in off_ix], "enroll_date": dstr(enr_date),
        "status": np.where(wd_flag, "Withdrawn", "Completed")}), ld(t))
    cond = [final >= 90, final >= 80, final >= 70, final >= 60, final >= 50, final >= 40]
    letter = np.select(cond, ["O", "A+", "A", "B+", "B", "C"], "F")
    pts = np.select(cond, [10, 9, 8, 7, 6, 5], 0)
    g = ~wd_flag
    emit("reg_grades", pd.DataFrame({
        "enrollment_id": [f"EN{x:08d}" for x in Et.eid[g]], "final_marks": final[g],
        "letter_grade": letter[g], "grade_points": pts[g],
        "result_date": str(T_END[t] + np.timedelta64(14, "D"))}), ld(t))
 
 
def dirty_students(df):
    df = df.copy()
    m = rng.random(len(df))
    df.loc[m < .25, "gender"] = df.loc[m < .25, "gender"].map({"Male": "M", "Female": "F", "Other": "O"})
    df.loc[(m >= .25) & (m < .30), "gender"] = df.gender.str.lower()
    sw = rng.random(len(df)) < .2
    df.loc[sw, "dob"] = pd.to_datetime(df.loc[sw, "dob"]).dt.strftime("%d-%m-%Y")
    pc = rng.random(len(df)) < .02
    df.loc[pc, "program_code"] = " " + df.loc[pc, "program_code"].str.lower() + " "
    df.loc[rng.random(len(df)) < .03, "email"] = ""
    dup = df.sample(frac=.015, random_state=1).copy()
    dup["full_name"] = dup.full_name.str.upper() + " "
    dup["last_updated"] = (pd.to_datetime(dup.last_updated) - pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d")
    return pd.concat([df, dup]).sample(frac=1, random_state=2)
 
 
emit("sis_students", dirty_students(df1), LOAD1)
emit("sis_students", dirty_students(df2), LOAD2)
 
 
def post_dirty(table, load):
    f = os.path.join(args.out, table, "load_date=" + load, table + ".csv")
    df = pd.read_csv(f, dtype=str, keep_default_na=False)
    if table == "att_records":
        df = pd.concat([df, df.sample(frac=.0002, random_state=3)])
        o = df.sample(frac=.0005, random_state=4).copy()
        o["student_id"] = "S9999" + o.student_id.str[-5:]
        df = pd.concat([df, o])
    if table == "lms_assessment_scores":
        df.loc[df.sample(frac=.003, random_state=5).index, "marks_obtained"] = ""
        df.loc[df.sample(frac=.001, random_state=6).index, "marks_obtained"] = "999"
    if table == "reg_grades":
        i = df.sample(frac=.01, random_state=7).index
        df.loc[i, "letter_grade"] = " " + df.loc[i, "letter_grade"].str.lower()
    if table == "reg_enrollments":
        df = pd.concat([df, df.sample(frac=.003, random_state=8)])
    df.to_csv(f, index=False)
 
 
for tb in ["att_records", "lms_assessment_scores", "reg_grades", "reg_enrollments"]:
    for ldt in (LOAD1, LOAD2):
        post_dirty(tb, ldt)
 
print("students", n, "enrollments", len(E), "offerings", n_off)
