CREATE TABLE IF NOT EXISTS uni_dwh.dim_date (
    date_key INT, full_date DATE, day_of_week INT, day_name STRING,
    day_of_month INT, month_num INT, month_name STRING, quarter_num INT,
    year_num INT, week_of_year INT, is_weekend BOOLEAN
) STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.dim_term (
    term_key INT, term_code STRING, term_name STRING, academic_year STRING,
    semester_type STRING, start_date DATE, end_date DATE, term_seq INT
) STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.dim_student (
    student_key BIGINT, student_id STRING, full_name STRING, gender STRING,
    birth_year INT, admission_year INT, program_code STRING,
    scholarship_status STRING, home_state STRING, status STRING,
    effective_from DATE, effective_to DATE, is_current BOOLEAN
)
STORED AS ORC
TBLPROPERTIES ('transactional'='true');
 
CREATE TABLE IF NOT EXISTS uni_dwh.dim_program (
    program_key BIGINT, program_code STRING, program_name STRING,
    degree_level STRING, duration_years INT, dept_code STRING,
    dept_name STRING, faculty_name STRING
) STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.dim_course (
    course_key BIGINT, course_code STRING, course_title STRING, credits INT,
    course_type STRING, dept_code STRING, dept_name STRING, faculty_name STRING
) STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.dim_instructor (
    instructor_key BIGINT, instructor_id STRING, full_name STRING,
    dept_name STRING, designation STRING, hire_date DATE
) STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.dim_grade (
    grade_key INT, letter_grade STRING, grade_points INT,
    pass_flag BOOLEAN, performance_band STRING
) STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.dim_assessment_type (
    type_key INT, type_name STRING, category STRING
) STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.dim_attendance_status (
    status_key INT, status_code STRING, status_name STRING,
    counts_as_attended BOOLEAN, in_denominator BOOLEAN
) STORED AS ORC;
 
CREATE TABLE IF NOT EXISTS uni_dwh.fact_enrollment_outcome (
    enrollment_id STRING, offering_id STRING, section STRING,
    student_key BIGINT, course_key BIGINT, instructor_key BIGINT,
    program_key BIGINT, grade_key INT,
    credits_attempted INT, credits_earned INT,
    final_marks DECIMAL(5,2), grade_points INT, assessment_avg_pct DECIMAL(5,2),
    sessions_total INT, sessions_attended INT, attendance_pct DECIMAL(5,2),
    is_pass BOOLEAN, is_withdrawn BOOLEAN
)
PARTITIONED BY (term_key INT)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');
 
CREATE TABLE IF NOT EXISTS uni_dwh.fact_assessment_score (
    assessment_id STRING, offering_id STRING,
    student_key BIGINT, course_key BIGINT, instructor_key BIGINT,
    assessment_type_key INT, due_date_key INT, submitted_date_key INT,
    marks_obtained DECIMAL(6,2), max_marks INT, weight_pct INT,
    pct_score DECIMAL(6,2), weighted_points DECIMAL(6,3),
    days_late INT, is_late BOOLEAN
)
PARTITIONED BY (term_key INT)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');
 
CREATE TABLE IF NOT EXISTS uni_dwh.fact_attendance (
    session_id STRING, session_type STRING,
    student_key BIGINT, course_key BIGINT, instructor_key BIGINT,
    session_date_key INT, attendance_status_key INT,
    is_present INT, is_late INT, is_excused INT
)
PARTITIONED BY (term_key INT)
CLUSTERED BY (student_key) INTO 8 BUCKETS
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');
 
CREATE TABLE IF NOT EXISTS uni_dwh.fact_term_gpa (
    student_key BIGINT, program_key BIGINT,
    courses_taken INT, courses_failed INT,
    credits_attempted INT, credits_earned INT,
    sgpa DECIMAL(4,2), cgpa DECIMAL(4,2), cum_credits_earned INT,
    avg_attendance_pct DECIMAL(5,2), academic_standing STRING, is_at_risk BOOLEAN
)
PARTITIONED BY (term_key INT)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');
