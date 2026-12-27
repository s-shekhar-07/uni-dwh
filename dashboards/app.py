import os
import pandas as pd
import plotly.express as px
import streamlit as st

DIR = os.environ.get("MART_DIR", "exports")
NAVY, BLUE, GOLD = "#0B1F3A", "#1F4E8C", "#C9A227"
st.set_page_config(page_title="University Academic Performance", layout="wide")


@st.cache_data
def load(name):
    df = pd.read_csv(f"{DIR}/{name}.csv")
    df.columns = [c.split(".")[-1] for c in df.columns]
    return df


dept = load("dept_term_performance").sort_values("term_key")
course = load("course_difficulty")
risk = load("student_risk")
att = load("attendance_vs_grade").sort_values("attendance_band")
cohort = load("cohort_progression").sort_values("term_key")
terms = list(dict.fromkeys(dept.term_code))


def wavg(df, col, w):
    return (df[col] * df[w]).sum() / df[w].sum()


page = st.sidebar.radio("Page", ["1 Executive overview", "2 Departments", "3 Course analytics",
                                 "4 Attendance and performance", "5 At-risk students"])
st.sidebar.caption("Source: Hive marts exported to CSV")

if page.startswith("1"):
    st.title("Executive overview")
    faculties = st.sidebar.multiselect("Faculty", sorted(dept.faculty_name.unique()),
                                       default=sorted(dept.faculty_name.unique()))
    term = st.sidebar.selectbox("Term", terms, index=len(terms) - 1)
    d = dept[dept.faculty_name.isin(faculties)]
    cur = d[d.term_code == term]
    coh = cohort[cohort.term_code == term]
    c1, c2, c3, c4, c5 = st.columns(5)
    c1.metric("Course enrollments", f"{int(cur.enrollments.sum()):,}")
    c2.metric("Average CGPA", f"{wavg(coh, 'avg_cgpa', 'students_active'):.2f}")
    c3.metric("Pass rate", f"{wavg(cur, 'pass_rate_pct', 'graded_enrollments'):.1f}%")
    c4.metric("Avg attendance", f"{wavg(cur, 'avg_attendance_pct', 'enrollments'):.1f}%")
    c5.metric("At-risk students", f"{int(coh.at_risk_students.sum()):,}")
    rows = []
    for (tk, tc), g in d.groupby(["term_key", "term_code"]):
        rows.append({"term_key": tk, "term_code": tc,
                     "pass_rate_pct": wavg(g, "pass_rate_pct", "graded_enrollments"),
                     "avg_marks": wavg(g, "avg_marks", "graded_enrollments")})
    trend = pd.DataFrame(rows)
    left, right = st.columns(2)
    fig = px.line(trend, x="term_code", y="pass_rate_pct", markers=True,
                  title="Pass rate by term (%)", color_discrete_sequence=[BLUE])
    left.plotly_chart(fig, width="stretch")
    fig = px.line(trend, x="term_code", y="avg_marks", markers=True,
                  title="Average marks by term", color_discrete_sequence=[GOLD])
    right.plotly_chart(fig, width="stretch")
    rank = cur.sort_values("pass_rate_pct")
    fig = px.bar(rank, x="pass_rate_pct", y="dept_name", orientation="h",
                 title=f"Pass rate by department, {term}", color_discrete_sequence=[BLUE])
    st.plotly_chart(fig, width="stretch")

elif page.startswith("2"):
    st.title("Departments and programs")
    metric = st.selectbox("Metric", ["pass_rate_pct", "avg_marks", "withdrawal_rate_pct",
                                     "avg_attendance_pct", "credit_weighted_gpa"])
    pivot = dept.pivot_table(index="dept_name", columns="term_code", values=metric)
    pivot = pivot[[t for t in terms if t in pivot.columns]]
    fig = px.imshow(pivot, aspect="auto", color_continuous_scale=["#EAF0F8", BLUE, NAVY],
                    title=f"{metric} by department and term")
    st.plotly_chart(fig, width="stretch")
    fig = px.scatter(dept, x="avg_attendance_pct", y="pass_rate_pct", color="faculty_name",
                     size="enrollments", hover_name="dept_name",
                     title="Attendance versus pass rate (each point is a department and term)")
    st.plotly_chart(fig, width="stretch")

elif page.startswith("3"):
    st.title("Course analytics")
    term = st.sidebar.selectbox("Term", terms, index=len(terms) - 1)
    min_n = st.sidebar.slider("Minimum enrollments", 20, 200, 20)
    c = course[(course.term_code == term) & (course.enrollments >= min_n)]
    top = c.sort_values("fail_or_withdraw_pct", ascending=False).head(10)
    st.subheader("Ten highest fail-or-withdraw courses")
    st.dataframe(top[["course_code", "course_title", "dept_name", "course_type", "enrollments",
                      "avg_marks", "fail_pct", "withdrawal_pct", "fail_or_withdraw_pct"]],
                 width="stretch", hide_index=True)
    fig = px.box(c, x="course_type", y="avg_marks", color="course_type",
                 title="Average marks, core versus elective")
    st.plotly_chart(fig, width="stretch")

elif page.startswith("4"):
    st.title("Does attendance matter?")
    left, right = st.columns(2)
    fig = px.bar(att, x="attendance_band", y="pass_rate_pct", title="Pass rate by attendance band (%)",
                 color_discrete_sequence=[BLUE])
    left.plotly_chart(fig, width="stretch")
    fig = px.bar(att, x="attendance_band", y="avg_marks", title="Average marks by attendance band",
                 color_discrete_sequence=[GOLD])
    right.plotly_chart(fig, width="stretch")
    st.dataframe(att, width="stretch", hide_index=True)

else:
    st.title("At-risk students")
    st.caption("Student references are salted hashes, not student ids.")
    tiers = st.sidebar.multiselect("Risk tier", ["High", "Medium", "Low"], default=["High", "Medium"])
    progs = st.sidebar.multiselect("Program", sorted(risk.program_code.unique()))
    r = risk[risk.risk_tier.isin(tiers)]
    if progs:
        r = r[r.program_code.isin(progs)]
    counts = risk.groupby("risk_tier").size().reset_index(name="students")
    fig = px.bar(counts, x="risk_tier", y="students", color="risk_tier",
                 color_discrete_map={"High": "#B42318", "Medium": GOLD, "Low": BLUE},
                 title="Active students by risk tier")
    st.plotly_chart(fig, width="stretch")
    st.dataframe(r.sort_values(["risk_tier", "cgpa"]), width="stretch", hide_index=True)
