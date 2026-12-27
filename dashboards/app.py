import os
import pandas as pd
import plotly.express as px
import streamlit as st

DIR = os.environ.get("MART_DIR", "exports")
NAVY, BLUE, GOLD = "#0B1F3A", "#1F4E8C", "#C9A227"
SLATE, RED, TEAL = "#475569", "#B42318", "#0F766E"
PALETTE = [BLUE, GOLD, TEAL, "#6366F1", "#D97706", "#0284C7"]
PLOT_CFG = {"displayModeBar": False}

st.set_page_config(
    page_title="University Academic Performance",
    page_icon="🎓",
    layout="wide",
    initial_sidebar_state="expanded",
)

st.markdown(
    """
    <style>
      .block-container { padding-top: 1.5rem; padding-bottom: 2rem; }
      div[data-testid="stMetric"] {
        background-color: #FFFFFF;
        border: 1px solid #E2E8F0;
        border-top: 3px solid #1F4E8C;
        border-radius: 10px;
        padding: 14px 18px;
        box-shadow: 0 1px 3px rgba(15, 23, 42, 0.06);
      }
      div[data-testid="stMetricLabel"] {
        color: #475569;
        font-size: 0.85rem;
        font-weight: 600;
      }
      div[data-testid="stMetricValue"] {
        color: #0B1F3A;
        font-weight: 700;
      }
      section[data-testid="stSidebar"] {
        border-right: 1px solid #E2E8F0;
      }
      h1 { color: #0B1F3A; letter-spacing: -0.02em; }
      h2, h3 { color: #0F172A; }
    </style>
    """,
    unsafe_allow_html=True,
)


@st.cache_data
def load(name):
    df = pd.read_csv(f"{DIR}/{name}.csv")
    df.columns = [c.split(".")[-1] for c in df.columns]
    return df


def wavg(df, col, w):
    denom = df[w].sum()
    return (df[col] * df[w]).sum() / denom if denom else 0.0


def style_fig(fig, x_title=None, y_title=None, height=380, hovermode="x unified"):
    fig.update_layout(
        template="plotly_white",
        height=height,
        margin=dict(l=20, r=20, t=50, b=20),
        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",
        font=dict(color="#0F172A", size=12),
        title=dict(font=dict(size=15, color=NAVY)),
        hovermode=hovermode,
        legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1, title=None),
    )
    fig.update_xaxes(title_text=x_title, showgrid=False, linecolor="#CBD5E1")
    fig.update_yaxes(title_text=y_title, gridcolor="#E2E8F0", zeroline=False)
    return fig


dept = load("dept_term_performance").sort_values("term_key")
course = load("course_difficulty")
risk = load("student_risk")
att = load("attendance_vs_grade").sort_values("attendance_band")
cohort = load("cohort_progression").sort_values("term_key")
terms = list(dict.fromkeys(dept.term_code))

METRIC_LABELS = {
    "pass_rate_pct": "Pass Rate (%)",
    "avg_marks": "Average Marks",
    "withdrawal_rate_pct": "Withdrawal Rate (%)",
    "avg_attendance_pct": "Average Attendance (%)",
    "credit_weighted_gpa": "Credit-Weighted GPA",
}

st.sidebar.markdown("### 🎓 University DWH")
st.sidebar.caption("Apache Hive 4.2.0 • ORC Star Schema")
st.sidebar.divider()
page = st.sidebar.radio(
    "Navigation",
    [
        "1 Executive overview",
        "2 Departments",
        "3 Course analytics",
        "4 Attendance & cohorts",
        "5 At-risk students",
    ],
)
st.sidebar.divider()

if page.startswith("1"):
    st.title("Executive Overview")
    st.caption("University-wide academic performance, attendance, and risk indicators across terms.")

    faculties = st.sidebar.multiselect(
        "Faculty", sorted(dept.faculty_name.unique()), default=sorted(dept.faculty_name.unique())
    )
    term = st.sidebar.selectbox("Term", terms, index=len(terms) - 1)

    if not faculties:
        st.warning("Select at least one faculty from the sidebar to view metrics.")
        st.stop()

    d = dept[dept.faculty_name.isin(faculties)]
    cur = d[d.term_code == term]
    coh = cohort[cohort.term_code == term]

    term_idx = terms.index(term)
    prev_term = terms[term_idx - 1] if term_idx > 0 else None
    prev_cur = d[d.term_code == prev_term] if prev_term else pd.DataFrame()
    prev_coh = cohort[cohort.term_code == prev_term] if prev_term else pd.DataFrame()

    enr_now = int(cur.enrollments.sum())
    cgpa_now = wavg(coh, "avg_cgpa", "students_active")
    pass_now = wavg(cur, "pass_rate_pct", "graded_enrollments")
    att_now = wavg(cur, "avg_attendance_pct", "enrollments")
    risk_now = int(coh.at_risk_students.sum())

    enr_d = f"{enr_now - int(prev_cur.enrollments.sum()):+,}" if len(prev_cur) else None
    cgpa_d = f"{cgpa_now - wavg(prev_coh, 'avg_cgpa', 'students_active'):+.2f}" if len(prev_coh) else None
    pass_d = f"{pass_now - wavg(prev_cur, 'pass_rate_pct', 'graded_enrollments'):+.1f}%" if len(prev_cur) else None
    att_d = f"{att_now - wavg(prev_cur, 'avg_attendance_pct', 'enrollments'):+.1f}%" if len(prev_cur) else None
    risk_d = f"{risk_now - int(prev_coh.at_risk_students.sum()):+,}" if len(prev_coh) else None

    c1, c2, c3, c4, c5 = st.columns(5)
    c1.metric("Course Enrollments", f"{enr_now:,}", delta=enr_d)
    c2.metric("Average CGPA", f"{cgpa_now:.2f}", delta=cgpa_d)
    c3.metric("Pass Rate", f"{pass_now:.1f}%", delta=pass_d)
    c4.metric("Avg Attendance", f"{att_now:.1f}%", delta=att_d)
    c5.metric("At-Risk Students", f"{risk_now:,}", delta=risk_d, delta_color="inverse")

    rows = []
    for (tk, tc), g in d.groupby(["term_key", "term_code"]):
        rows.append(
            {
                "term_key": tk,
                "term_code": tc,
                "pass_rate_pct": wavg(g, "pass_rate_pct", "graded_enrollments"),
                "avg_marks": wavg(g, "avg_marks", "graded_enrollments"),
            }
        )
    trend = pd.DataFrame(rows).sort_values("term_key")

    left, right = st.columns(2)
    fig = px.area(
        trend, x="term_code", y="pass_rate_pct", markers=True,
        title="Pass Rate by Term (%)", color_discrete_sequence=[BLUE],
    )
    fig.update_traces(fillcolor="rgba(31, 78, 140, 0.10)", line=dict(width=2.5))
    fig.update_yaxes(range=[max(0, trend.pass_rate_pct.min() - 1.5), min(100, trend.pass_rate_pct.max() + 1.0)])
    left.plotly_chart(style_fig(fig, "Academic Term", "Pass Rate (%)"), width="stretch", config=PLOT_CFG)

    fig = px.area(
        trend, x="term_code", y="avg_marks", markers=True,
        title="Average Marks by Term", color_discrete_sequence=[GOLD],
    )
    fig.update_traces(fillcolor="rgba(201, 162, 39, 0.12)", line=dict(width=2.5))
    fig.update_yaxes(range=[max(0, trend.avg_marks.min() - 1.0), trend.avg_marks.max() + 0.8])
    right.plotly_chart(style_fig(fig, "Academic Term", "Average Marks"), width="stretch", config=PLOT_CFG)

    rank = cur.sort_values("pass_rate_pct")
    fig = px.bar(
        rank, x="pass_rate_pct", y="dept_name", orientation="h",
        text="pass_rate_pct", title=f"Pass Rate by Department ({term})",
        color="pass_rate_pct", color_continuous_scale=["#93C5FD", BLUE, NAVY],
    )
    fig.update_traces(texttemplate="%{text:.1f}%", textposition="outside")
    fig.update_coloraxes(showscale=False)
    fig.update_xaxes(range=[0, min(105, rank.pass_rate_pct.max() + 8)])
    st.plotly_chart(style_fig(fig, "Pass Rate (%)", "", height=440, hovermode="y"), width="stretch", config=PLOT_CFG)

elif page.startswith("2"):
    st.title("Departments & Programs")
    st.caption("Compare departmental outcomes across terms and evaluate attendance-to-pass correlation.")

    metric = st.selectbox("Select Metric", list(METRIC_LABELS.keys()), format_func=lambda k: METRIC_LABELS[k])
    label = METRIC_LABELS[metric]

    pivot = dept.pivot_table(index="dept_name", columns="term_code", values=metric)
    pivot = pivot[[t for t in terms if t in pivot.columns]]
    fig = px.imshow(
        pivot, text_auto=".1f", aspect="auto",
        color_continuous_scale=["#EFF6FF", BLUE, NAVY],
        title=f"{label} by Department and Term",
    )
    fig.update_coloraxes(colorbar_title=label)
    st.plotly_chart(style_fig(fig, "Academic Term", "", height=480, hovermode="closest"), width="stretch", config=PLOT_CFG)

    fig = px.scatter(
        dept, x="avg_attendance_pct", y="pass_rate_pct", color="faculty_name",
        size="enrollments", hover_name="dept_name", hover_data=["term_code", "avg_marks"],
        color_discrete_sequence=PALETTE,
        title="Attendance vs. Pass Rate (Bubble Size = Enrollments)",
    )
    st.plotly_chart(
        style_fig(fig, "Average Attendance (%)", "Pass Rate (%)", height=440, hovermode="closest"),
        width="stretch", config=PLOT_CFG,
    )

elif page.startswith("3"):
    st.title("Course Analytics")
    st.caption("Identify high-attrition courses and compare core vs. elective mark distributions.")

    term = st.sidebar.selectbox("Term", terms, index=len(terms) - 1)
    min_n = st.sidebar.slider("Minimum Enrollments", 20, 200, 20)
    c = course[(course.term_code == term) & (course.enrollments >= min_n)]
    top = c.sort_values("fail_or_withdraw_pct", ascending=False).head(10)

    left, right = st.columns([1.2, 1])
    fig = px.bar(
        top.sort_values("fail_or_withdraw_pct"),
        x="fail_or_withdraw_pct", y="course_code", orientation="h",
        hover_data=["course_title", "dept_name", "enrollments"],
        text="fail_or_withdraw_pct",
        color="fail_or_withdraw_pct", color_continuous_scale=["#FDE68A", "#EA580C", RED],
        title=f"Top 10 Highest Fail/Withdraw Courses ({term})",
    )
    fig.update_traces(texttemplate="%{text:.1f}%", textposition="outside")
    fig.update_coloraxes(showscale=False)
    left.plotly_chart(style_fig(fig, "Fail or Withdraw (%)", "", height=400, hovermode="y"), width="stretch", config=PLOT_CFG)

    fig = px.box(
        c, x="course_type", y="avg_marks", color="course_type",
        color_discrete_sequence=[BLUE, GOLD],
        title=f"Average Marks: Core vs. Elective ({term})",
    )
    right.plotly_chart(style_fig(fig, "Course Type", "Average Marks", height=400, hovermode="closest"), width="stretch", config=PLOT_CFG)

    st.subheader("Course Difficulty Breakdown")
    st.dataframe(
        top[
            [
                "course_code", "course_title", "dept_name", "course_type",
                "enrollments", "avg_marks", "fail_pct", "withdrawal_pct", "fail_or_withdraw_pct",
            ]
        ],
        width="stretch",
        hide_index=True,
        column_config={
            "course_code": "Code",
            "course_title": "Course Title",
            "dept_name": "Department",
            "course_type": "Type",
            "enrollments": st.column_config.NumberColumn("Enrollments", format="%d"),
            "avg_marks": st.column_config.NumberColumn("Avg Marks", format="%.1f"),
            "fail_pct": st.column_config.NumberColumn("Fail %", format="%.1f%%"),
            "withdrawal_pct": st.column_config.NumberColumn("Withdraw %", format="%.1f%%"),
            "fail_or_withdraw_pct": st.column_config.ProgressColumn(
                "Fail / Withdraw %", min_value=0, max_value=100, format="%.1f%%"
            ),
        },
    )

elif page.startswith("4"):
    st.title("Attendance & Cohort Progression")
    st.caption("Evaluate how attendance bands impact outcomes and track admission cohorts over time.")

    left, right = st.columns(2)
    fig = px.bar(
        att, x="attendance_band", y="pass_rate_pct", text="pass_rate_pct",
        title="Pass Rate by Attendance Band (%)", color_discrete_sequence=[BLUE],
    )
    fig.update_traces(texttemplate="%{text:.1f}%", textposition="outside")
    fig.update_yaxes(range=[0, 108])
    left.plotly_chart(style_fig(fig, "Attendance Band", "Pass Rate (%)"), width="stretch", config=PLOT_CFG)

    fig = px.bar(
        att, x="attendance_band", y="avg_marks", text="avg_marks",
        title="Average Marks by Attendance Band", color_discrete_sequence=[GOLD],
    )
    fig.update_traces(texttemplate="%{text:.1f}", textposition="outside")
    fig.update_yaxes(range=[0, max(100, att.avg_marks.max() + 12)])
    right.plotly_chart(style_fig(fig, "Attendance Band", "Average Marks"), width="stretch", config=PLOT_CFG)

    cohort_plot = cohort.copy()
    cohort_plot["admission_year"] = cohort_plot["admission_year"].astype(str)
    fig = px.line(
        cohort_plot, x="term_code", y="avg_cgpa", color="admission_year", markers=True,
        color_discrete_sequence=PALETTE,
        title="Cohort CGPA Progression Across Terms",
    )
    fig.update_traces(line=dict(width=2.5))
    st.plotly_chart(style_fig(fig, "Academic Term", "Average CGPA", height=380), width="stretch", config=PLOT_CFG)

    st.dataframe(
        att,
        width="stretch",
        hide_index=True,
        column_config={
            "attendance_band": "Attendance Band",
            "enrollments": st.column_config.NumberColumn("Enrollments", format="%d"),
            "avg_marks": st.column_config.NumberColumn("Avg Marks", format="%.2f"),
            "pass_rate_pct": st.column_config.ProgressColumn("Pass Rate %", min_value=0, max_value=100, format="%.1f%%"),
        },
    )

else:
    st.title("At-Risk Students")
    st.caption("Student references are salted PII hashes. Filter by tier or program to export advisor outreach lists.")

    tiers = st.sidebar.multiselect("Risk Tier", ["High", "Medium", "Low"], default=["High", "Medium"])
    progs = st.sidebar.multiselect("Program", sorted(risk.program_code.unique()))
    r = risk[risk.risk_tier.isin(tiers)]
    if progs:
        r = r[r.program_code.isin(progs)]

    tier_counts = risk["risk_tier"].value_counts()
    k1, k2, k3 = st.columns(3)
    k1.metric("High Risk", f"{int(tier_counts.get('High', 0)):,}")
    k2.metric("Medium Risk", f"{int(tier_counts.get('Medium', 0)):,}")
    k3.metric("Low Risk", f"{int(tier_counts.get('Low', 0)):,}")

    left, right = st.columns([1, 1.4])
    counts = risk.groupby("risk_tier").size().reset_index(name="students")
    fig = px.pie(
        counts, names="risk_tier", values="students", hole=0.55,
        color="risk_tier", color_discrete_map={"High": RED, "Medium": GOLD, "Low": BLUE},
        title="Active Students by Risk Tier",
    )
    fig.update_traces(textposition="inside", textinfo="percent+label")
    left.plotly_chart(style_fig(fig, height=380, hovermode="closest"), width="stretch", config=PLOT_CFG)

    fig = px.scatter(
        r, x="avg_attendance_pct", y="cgpa", color="risk_tier",
        hover_data=["program_code", "courses_failed", "latest_term"],
        color_discrete_map={"High": RED, "Medium": GOLD, "Low": BLUE},
        title="CGPA vs. Attendance (Filtered Students)",
    )
    right.plotly_chart(
        style_fig(fig, "Average Attendance (%)", "CGPA", height=380, hovermode="closest"),
        width="stretch", config=PLOT_CFG,
    )

    h1, h2 = st.columns([3, 1])
    h1.subheader(f"Filtered Student List ({len(r):,} students)")
    h2.download_button(
        "Download CSV",
        data=r.to_csv(index=False).encode("utf-8"),
        file_name="at_risk_students_filtered.csv",
        mime="text/csv",
        width="stretch",
    )
    st.dataframe(
        r.sort_values(["risk_tier", "cgpa"]),
        width="stretch",
        hide_index=True,
        column_config={
            "student_ref": "Student Ref (Hashed)",
            "program_code": "Program",
            "admission_year": "Cohort",
            "latest_term": "Latest Term",
            "cgpa": st.column_config.NumberColumn("CGPA", format="%.2f"),
            "sgpa": st.column_config.NumberColumn("SGPA", format="%.2f"),
            "avg_attendance_pct": st.column_config.ProgressColumn(
                "Attendance %", min_value=0, max_value=100, format="%.1f%%"
            ),
            "courses_failed": st.column_config.NumberColumn("Courses Failed", format="%d"),
            "risk_tier": "Risk Tier",
        },
    )
