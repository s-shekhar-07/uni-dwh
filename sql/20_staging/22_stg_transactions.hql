DROP TABLE IF EXISTS uni_stg.offerings;
CREATE TABLE uni_stg.offerings STORED AS ORC AS
SELECT
    trim(offering_id) AS offering_id,
    upper(trim(course_code)) AS course_code,
    upper(trim(term_code)) AS term_code,
    trim(section) AS section,
    trim(instructor_id) AS instructor_id,
    CAST(capacity AS INT) AS capacity
FROM uni_raw.erp_course_offerings
WHERE load_date = '${hivevar:load_date}';
 
DROP TABLE IF EXISTS uni_stg.enrollments;
CREATE TABLE uni_stg.enrollments STORED AS ORC AS
SELECT enrollment_id, student_id, offering_id, enroll_date, status
FROM (
    SELECT
        trim(enrollment_id) AS enrollment_id,
        trim(student_id) AS student_id,
        trim(offering_id) AS offering_id,
        CAST(enroll_date AS DATE) AS enroll_date,
        initcap(lower(trim(status))) AS status,
        row_number() OVER (PARTITION BY trim(enrollment_id)
            ORDER BY enroll_date DESC) AS rn
    FROM uni_raw.reg_enrollments
    WHERE load_date = '${hivevar:load_date}'
) t
WHERE rn = 1;
 
DROP TABLE IF EXISTS uni_stg.grades;
CREATE TABLE uni_stg.grades STORED AS ORC AS
SELECT enrollment_id, final_marks, letter_grade, grade_points, result_date
FROM (
    SELECT
        trim(enrollment_id) AS enrollment_id,
        CAST(nullif(trim(final_marks), '') AS DECIMAL(5,2)) AS final_marks,
        upper(trim(letter_grade)) AS letter_grade,
        CAST(nullif(trim(grade_points), '') AS INT) AS grade_points,
        CAST(result_date AS DATE) AS result_date,
        row_number() OVER (PARTITION BY trim(enrollment_id)
            ORDER BY result_date DESC) AS rn
    FROM uni_raw.reg_grades
    WHERE load_date = '${hivevar:load_date}'
) t
WHERE rn = 1;
 
DROP TABLE IF EXISTS uni_stg.assessments;
CREATE TABLE uni_stg.assessments STORED AS ORC AS
SELECT
    trim(assessment_id) AS assessment_id,
    trim(offering_id) AS offering_id,
    trim(assessment_type) AS assessment_type,
    CAST(max_marks AS INT) AS max_marks,
    CAST(weight_pct AS INT) AS weight_pct,
    CAST(due_date AS DATE) AS due_date
FROM uni_raw.lms_assessments
WHERE load_date = '${hivevar:load_date}';
 
DROP TABLE IF EXISTS uni_stg.assessment_scores_typed;
CREATE TABLE uni_stg.assessment_scores_typed STORED AS ORC AS
SELECT
    a.assessment_id, a.offering_id, trim(s.student_id) AS student_id,
    a.assessment_type, a.max_marks, a.weight_pct, a.due_date,
    CAST(nullif(trim(s.marks_obtained), '') AS DECIMAL(6,2)) AS marks_obtained,
    CAST(s.submitted_date AS DATE) AS submitted_date
FROM uni_raw.lms_assessment_scores s
JOIN uni_stg.assessments a ON trim(s.assessment_id) = a.assessment_id
WHERE s.load_date = '${hivevar:load_date}';
 
DROP TABLE IF EXISTS uni_stg.assessment_scores;
CREATE TABLE uni_stg.assessment_scores STORED AS ORC AS
SELECT
    assessment_id, offering_id, student_id, assessment_type, max_marks,
    weight_pct, due_date, marks_obtained, submitted_date,
    CAST(100 * marks_obtained / max_marks AS DECIMAL(6,2)) AS pct_score,
    GREATEST(datediff(submitted_date, due_date), 0) AS days_late,
    (datediff(submitted_date, due_date) > 0) AS is_late
FROM uni_stg.assessment_scores_typed
WHERE marks_obtained IS NOT NULL
    AND marks_obtained BETWEEN 0 AND max_marks;
 
DROP TABLE IF EXISTS uni_stg.score_summary;
CREATE TABLE uni_stg.score_summary STORED AS ORC AS
SELECT offering_id, student_id, CAST(AVG(pct_score) AS DECIMAL(5,2)) AS avg_pct
FROM uni_stg.assessment_scores
GROUP BY offering_id, student_id;
 
DROP TABLE IF EXISTS uni_stg.att_sessions;
CREATE TABLE uni_stg.att_sessions STORED AS ORC AS
SELECT
    trim(session_id) AS session_id,
    trim(offering_id) AS offering_id,
    CAST(session_date AS DATE) AS session_date,
    trim(session_type) AS session_type
FROM uni_raw.att_sessions
WHERE load_date = '${hivevar:load_date}';
 
DROP TABLE IF EXISTS uni_stg.att_typed;
CREATE TABLE uni_stg.att_typed STORED AS ORC AS
SELECT
    trim(session_id) AS session_id,
    trim(student_id) AS student_id,
    upper(trim(status)) AS status,
    row_number() OVER (PARTITION BY trim(session_id), trim(student_id)
        ORDER BY upper(trim(status))) AS rn
FROM uni_raw.att_records
WHERE load_date = '${hivevar:load_date}';
 
DROP TABLE IF EXISTS uni_stg.att_records;
CREATE TABLE uni_stg.att_records STORED AS ORC AS
SELECT t.session_id, t.student_id, t.status
FROM uni_stg.att_typed t
JOIN (SELECT DISTINCT student_id FROM uni_dwh.dim_student) d
    ON t.student_id = d.student_id
WHERE t.rn = 1;
 
DROP TABLE IF EXISTS uni_stg.att_summary;
CREATE TABLE uni_stg.att_summary STORED AS ORC AS
SELECT
    ses.offering_id,
    r.student_id,
    COUNT(*) AS sessions_total,
    SUM(CASE WHEN r.status IN ('P', 'L') THEN 1 ELSE 0 END) AS sessions_attended,
    SUM(CASE WHEN r.status = 'E' THEN 1 ELSE 0 END) AS sessions_excused,
    CAST(100 * SUM(CASE WHEN r.status IN ('P', 'L') THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*) - SUM(CASE WHEN r.status = 'E' THEN 1 ELSE 0 END), 0)
        AS DECIMAL(5,2)) AS attendance_pct
FROM uni_stg.att_records r
JOIN uni_stg.att_sessions ses ON r.session_id = ses.session_id
GROUP BY ses.offering_id, r.student_id;
 
INSERT OVERWRITE TABLE uni_stg.dq_rejects PARTITION (load_date = '${hivevar:load_date}')
SELECT source_table, rule_name, record_key, current_timestamp()
FROM (
    SELECT 'lms_assessment_scores' AS source_table, 'MARKS_MISSING' AS rule_name,
        concat_ws('|', assessment_id, student_id) AS record_key
    FROM uni_stg.assessment_scores_typed
    WHERE marks_obtained IS NULL
    UNION ALL
    SELECT 'lms_assessment_scores', 'MARKS_OUT_OF_RANGE',
        concat_ws('|', assessment_id, student_id)
    FROM uni_stg.assessment_scores_typed
    WHERE marks_obtained IS NOT NULL
        AND (marks_obtained < 0 OR marks_obtained > max_marks)
    UNION ALL
    SELECT 'att_records', 'ORPHAN_STUDENT', concat_ws('|', t.session_id, t.student_id)
    FROM uni_stg.att_typed t
    LEFT JOIN (SELECT DISTINCT student_id FROM uni_dwh.dim_student) d
        ON t.student_id = d.student_id
    WHERE t.rn = 1 AND d.student_id IS NULL
) r;
