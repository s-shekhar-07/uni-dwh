CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.att_records (
    session_id STRING,
    student_id STRING,
    status STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/att_records'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.att_sessions (
    session_id STRING,
    offering_id STRING,
    session_date STRING,
    session_type STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/att_sessions'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.erp_course_offerings (
    offering_id STRING,
    course_code STRING,
    term_code STRING,
    section STRING,
    instructor_id STRING,
    capacity STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/erp_course_offerings'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.erp_courses (
    course_code STRING,
    course_title STRING,
    dept_code STRING,
    credits STRING,
    course_type STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/erp_courses'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.erp_instructors (
    instructor_id STRING,
    full_name STRING,
    dept_code STRING,
    designation STRING,
    hire_date STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/erp_instructors'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.lms_assessment_scores (
    assessment_id STRING,
    student_id STRING,
    marks_obtained STRING,
    submitted_date STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/lms_assessment_scores'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.lms_assessments (
    assessment_id STRING,
    offering_id STRING,
    assessment_type STRING,
    max_marks STRING,
    weight_pct STRING,
    due_date STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/lms_assessments'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.ref_terms (
    term_code STRING,
    term_name STRING,
    academic_year STRING,
    start_date STRING,
    end_date STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/ref_terms'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.reg_enrollments (
    enrollment_id STRING,
    student_id STRING,
    offering_id STRING,
    enroll_date STRING,
    status STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/reg_enrollments'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.reg_grades (
    enrollment_id STRING,
    final_marks STRING,
    letter_grade STRING,
    grade_points STRING,
    result_date STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/reg_grades'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.sis_departments (
    dept_code STRING,
    dept_name STRING,
    faculty_name STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/sis_departments'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.sis_programs (
    program_code STRING,
    program_name STRING,
    dept_code STRING,
    degree_level STRING,
    duration_years STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/sis_programs'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS uni_raw.sis_students (
    student_id STRING,
    full_name STRING,
    gender STRING,
    dob STRING,
    admission_year STRING,
    program_code STRING,
    scholarship_status STRING,
    home_state STRING,
    status STRING,
    email STRING,
    last_updated STRING
)
PARTITIONED BY (load_date STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"')
STORED AS TEXTFILE
LOCATION 'file:///data/raw/sis_students'
TBLPROPERTIES ('skip.header.line.count'='1');
