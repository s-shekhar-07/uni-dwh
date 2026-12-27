# Data dictionary (draft)

## uni_dwh.dim_assessment_type

| column | type |
|---|---|
| type_key | int |
| type_name | string |
| category | string |

## uni_dwh.dim_attendance_status

| column | type |
|---|---|
| status_key | int |
| status_code | string |
| status_name | string |
| counts_as_attended | boolean |
| in_denominator | boolean |

## uni_dwh.dim_course

| column | type |
|---|---|
| course_key | bigint |
| course_code | string |
| course_title | string |
| credits | int |
| course_type | string |
| dept_code | string |
| dept_name | string |
| faculty_name | string |

## uni_dwh.dim_date

| column | type |
|---|---|
| date_key | int |
| full_date | date |
| day_of_week | int |
| day_name | string |
| day_of_month | int |
| month_num | int |
| month_name | string |
| quarter_num | int |
| year_num | int |
| week_of_year | int |
| is_weekend | boolean |

## uni_dwh.dim_grade

| column | type |
|---|---|
| grade_key | int |
| letter_grade | string |
| grade_points | int |
| pass_flag | boolean |
| performance_band | string |

## uni_dwh.dim_instructor

| column | type |
|---|---|
| instructor_key | bigint |
| instructor_id | string |
| full_name | string |
| dept_name | string |
| designation | string |
| hire_date | date |

## uni_dwh.dim_program

| column | type |
|---|---|
| program_key | bigint |
| program_code | string |
| program_name | string |
| degree_level | string |
| duration_years | int |
| dept_code | string |
| dept_name | string |
| faculty_name | string |

## uni_dwh.dim_student

| column | type |
|---|---|
| student_key | bigint |
| student_id | string |
| full_name | string |
| gender | string |
| birth_year | int |
| admission_year | int |
| program_code | string |
| scholarship_status | string |
| home_state | string |
| status | string |
| effective_from | date |
| effective_to | date |
| is_current | boolean |

## uni_dwh.dim_term

| column | type |
|---|---|
| term_key | int |
| term_code | string |
| term_name | string |
| academic_year | string |
| semester_type | string |
| start_date | date |
| end_date | date |
| term_seq | int |

## uni_dwh.dq_results

| column | type |
|---|---|
| run_id | string |
| check_name | string |
| severity | string |
| violations | bigint |
| checked_at | timestamp |

## uni_dwh.fact_assessment_score

| column | type |
|---|---|
| assessment_id | string |
| offering_id | string |
| student_key | bigint |
| course_key | bigint |
| instructor_key | bigint |
| assessment_type_key | int |
| due_date_key | int |
| submitted_date_key | int |
| marks_obtained | decimal(6 |
| max_marks | int |
| weight_pct | int |
| pct_score | decimal(6 |
| weighted_points | decimal(6 |
| days_late | int |
| is_late | boolean |
| term_key | int |
| term_key | int |

## uni_dwh.fact_attendance

| column | type |
|---|---|
| session_id | string |
| session_type | string |
| student_key | bigint |
| course_key | bigint |
| instructor_key | bigint |
| session_date_key | int |
| attendance_status_key | int |
| is_present | int |
| is_late | int |
| is_excused | int |
| term_key | int |
| term_key | int |

## uni_dwh.fact_enrollment_outcome

| column | type |
|---|---|
| enrollment_id | string |
| offering_id | string |
| section | string |
| student_key | bigint |
| course_key | bigint |
| instructor_key | bigint |
| program_key | bigint |
| grade_key | int |
| credits_attempted | int |
| credits_earned | int |
| final_marks | decimal(5 |
| grade_points | int |
| assessment_avg_pct | decimal(5 |
| sessions_total | int |
| sessions_attended | int |
| attendance_pct | decimal(5 |
| is_pass | boolean |
| is_withdrawn | boolean |
| term_key | int |
| term_key | int |

## uni_dwh.fact_term_gpa

| column | type |
|---|---|
| student_key | bigint |
| program_key | bigint |
| courses_taken | int |
| courses_failed | int |
| credits_attempted | int |
| credits_earned | int |
| sgpa | decimal(4 |
| cgpa | decimal(4 |
| cum_credits_earned | int |
| avg_attendance_pct | decimal(5 |
| academic_standing | string |
| is_at_risk | boolean |
| term_key | int |
| term_key | int |

## uni_mart.attendance_vs_grade

| column | type |
|---|---|
| attendance_band | string |
| enrollments | bigint |
| avg_marks | decimal(6 |
| pass_rate_pct | double |

## uni_mart.cohort_progression

| column | type |
|---|---|
| admission_year | int |
| term_key | int |
| term_code | string |
| term_seq | int |
| students_active | bigint |
| avg_cgpa | decimal(5 |
| avg_attendance_pct | decimal(6 |
| at_risk_students | bigint |

## uni_mart.course_difficulty

| column | type |
|---|---|
| term_code | string |
| course_code | string |
| course_title | string |
| course_type | string |
| dept_name | string |
| credits | int |
| enrollments | bigint |
| avg_marks | decimal(6 |
| stddev_marks | double |
| fail_pct | double |
| withdrawal_pct | double |
| fail_or_withdraw_pct | double |
| difficulty_rank_in_dept | int |

## uni_mart.dept_term_performance

| column | type |
|---|---|
| term_key | int |
| term_code | string |
| academic_year | string |
| dept_name | string |
| faculty_name | string |
| students_enrolled | bigint |
| enrollments | bigint |
| graded_enrollments | bigint |
| avg_marks | decimal(6 |
| credit_weighted_gpa | double |
| pass_rate_pct | double |
| withdrawal_rate_pct | double |
| avg_attendance_pct | decimal(6 |

## uni_mart.student_risk

| column | type |
|---|---|
| student_ref | string |
| program_code | string |
| admission_year | int |
| latest_term | string |
| cgpa | decimal(4 |
| sgpa | decimal(4 |
| avg_attendance_pct | decimal(5 |
| courses_failed | int |
| risk_tier | string |
