# Requirements: Student Academic Performance Data Warehouse

## 1. Purpose
University academic records are fragmented across four operational systems (Student Information System, Registrar/Enrollments, Learning Management System, and Attendance), making cross-functional analysis slow and error-prone. This Apache Hive data warehouse unifies those sources into a single star schema with historical tracking, automated data quality gates, and business-ready marts to support academic decision-making.

## 2. Stakeholders
| Stakeholder | Primary Goals | Key Questions |
| :--- | :--- | :--- |
| **Vice-Chancellor / Dean** | Monitor university-wide pass rates, CGPA trends, and cohort retention | Q1, Q2, Q6, Q13, Q19 |
| **Department Heads** | Identify high-failure courses, grading anomalies, and section variance | Q3, Q4, Q17, Q20 |
| **Program Coordinators** | Track credit completion, grade distributions, and program transfers | Q5, Q12, Q15 |
| **Academic Advisors** | Intervene early for low-CGPA, low-attendance, or declining students | Q7, Q8, Q14 |
| **Faculty / Course Leads** | Evaluate assessment difficulty, late submissions, and attendance impact | Q9, Q10, Q11, Q18 |
| **Scholarship Committee** | Compare academic outcomes across scholarship statuses | Q16 |

## 3. Business Questions & Dimensional Mapping
| # | Business Question | Fact Table | Dimensions |
| :--- | :--- | :--- | :--- |
| 1 | How has the university pass rate changed term by term? | `fact_enrollment_outcome` | `dim_term` |
| 2 | What is the pass rate by faculty and department per academic year? | `fact_enrollment_outcome` | `dim_term`, `dim_course` |
| 3 | Which courses in each department have the highest failure rates? | `fact_enrollment_outcome` | `dim_course`, `dim_term` |
| 4 | Do electives have different withdrawal rates than core courses? | `fact_enrollment_outcome` | `dim_course` |
| 5 | What is the grade distribution by program? | `fact_enrollment_outcome` | `dim_program`, `dim_grade` |
| 6 | How does average CGPA evolve for each admission cohort? | `fact_term_gpa` | `dim_student`, `dim_term` |
| 7 | Which active students currently have CGPA below 5.5? | `fact_term_gpa` | `dim_student`, `dim_term` |
| 8 | Which active students have attendance below 75 percent? | `fact_term_gpa` | `dim_student`, `dim_term` |
| 9 | Does attendance predict marks? | `fact_enrollment_outcome` | `dim_term`, `dim_course` |
| 10 | Do late submissions score lower? | `fact_assessment_score` | `dim_assessment_type`, `dim_date` |
| 11 | Which assessment type has the lowest average score? | `fact_assessment_score` | `dim_assessment_type`, `dim_course` |
| 12 | What is the credit completion rate by program? | `fact_enrollment_outcome` | `dim_program`, `dim_term` |
| 13 | What share of each cohort is still enrolled each term? | `fact_term_gpa` | `dim_student`, `dim_term` |
| 14 | Which students had two consecutive SGPA declines? | `fact_term_gpa` | `dim_student`, `dim_term` |
| 15 | How many students transferred programs, and how did they do afterwards? | `fact_enrollment_outcome` | `dim_student` (SCD2), `dim_program`, `dim_term` |
| 16 | Do average marks differ by scholarship status? | `fact_enrollment_outcome` | `dim_student` |
| 17 | Are some departments' sections far from their course average? | `fact_enrollment_outcome` | `dim_instructor`, `dim_course` |
| 18 | Does attendance differ by session type (lecture, tutorial, lab)? | `fact_attendance` | `dim_course`, `dim_term` |
| 19 | Which cohorts and programs lose the most students? | `fact_term_gpa` | `dim_student`, `dim_program`, `dim_term` |
| 20 | How does each course's difficulty rank change over terms? | `fact_enrollment_outcome` | `dim_course`, `dim_term` |

## 4. KPI Dictionary
| KPI | Definition / Formula | Source Fact Table |
| :--- | :--- | :--- |
| **Pass Rate (%)** | `100 * SUM(is_pass) / SUM(NOT is_withdrawn)` (excludes withdrawn rows from denominator) | `fact_enrollment_outcome` |
| **Failure / Withdrawal Rate (%)** | Share of enrollments resulting in grade `F` or `W` | `fact_enrollment_outcome` |
| **Credit Completion Rate (%)** | `100 * SUM(credits_earned) / SUM(credits_attempted)` | `fact_enrollment_outcome` |
| **Average Final Marks** | Mean `final_marks` across graded enrollments | `fact_enrollment_outcome` |
| **SGPA / CGPA** | Credit-weighted term GPA (SGPA) and cumulative GPA (CGPA) | `fact_term_gpa` |
| **Attendance (%)** | Percentage of scheduled sessions marked present | `fact_attendance` / `fact_enrollment_outcome` |
| **At-Risk Student Flag** | Active students with CGPA < 5.5, attendance < 75%, or consecutive SGPA drops | `fact_term_gpa` |
| **Cohort Retention Rate (%)** | Share of an admission cohort still enrolled in a given term | `fact_term_gpa` |