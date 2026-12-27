DROP TABLE IF EXISTS uni_mart.dept_term_performance;
CREATE TABLE uni_mart.dept_term_performance STORED AS ORC AS
SELECT
    dt.term_key, dt.term_code, dt.academic_year, dc.dept_name, dc.faculty_name,
    COUNT(DISTINCT ds.student_id) AS students_enrolled,
    COUNT(*) AS enrollments,
    SUM(CASE WHEN f.is_withdrawn THEN 0 ELSE 1 END) AS graded_enrollments,
    ROUND(AVG(f.final_marks), 2) AS avg_marks,
    ROUND(SUM(f.grade_points * f.credits_attempted)
        / SUM(CASE WHEN f.is_withdrawn THEN 0 ELSE f.credits_attempted END), 2)
        AS credit_weighted_gpa,
    ROUND(100 * SUM(CASE WHEN f.is_pass THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN f.is_withdrawn THEN 0 ELSE 1 END), 0), 2) AS pass_rate_pct,
    ROUND(100 * SUM(CASE WHEN f.is_withdrawn THEN 1 ELSE 0 END) / COUNT(*), 2)
        AS withdrawal_rate_pct,
    ROUND(AVG(f.attendance_pct), 2) AS avg_attendance_pct
FROM uni_dwh.fact_enrollment_outcome f
JOIN uni_dwh.dim_term dt ON f.term_key = dt.term_key
JOIN uni_dwh.dim_course dc ON f.course_key = dc.course_key
JOIN uni_dwh.dim_student ds ON f.student_key = ds.student_key
GROUP BY dt.term_key, dt.term_code, dt.academic_year, dc.dept_name, dc.faculty_name;
 
DROP TABLE IF EXISTS uni_mart.course_difficulty;
CREATE TABLE uni_mart.course_difficulty STORED AS ORC AS
SELECT
    c.*,
    rank() OVER (PARTITION BY c.dept_name, c.term_code
        ORDER BY c.fail_or_withdraw_pct DESC) AS difficulty_rank_in_dept
FROM (
    SELECT
        dt.term_code, dc.course_code, dc.course_title, dc.course_type,
        dc.dept_name, dc.credits,
        COUNT(*) AS enrollments,
        ROUND(AVG(f.final_marks), 2) AS avg_marks,
        ROUND(STDDEV_POP(f.final_marks), 2) AS stddev_marks,
        ROUND(100 * SUM(CASE WHEN f.is_withdrawn = FALSE AND f.is_pass = FALSE
            THEN 1 ELSE 0 END) / COUNT(*), 2) AS fail_pct,
        ROUND(100 * SUM(CASE WHEN f.is_withdrawn THEN 1 ELSE 0 END) / COUNT(*), 2)
            AS withdrawal_pct,
        ROUND(100 * SUM(CASE WHEN f.is_pass = FALSE THEN 1 ELSE 0 END) / COUNT(*), 2)
            AS fail_or_withdraw_pct
    FROM uni_dwh.fact_enrollment_outcome f
    JOIN uni_dwh.dim_term dt ON f.term_key = dt.term_key
    JOIN uni_dwh.dim_course dc ON f.course_key = dc.course_key
    GROUP BY dt.term_code, dc.course_code, dc.course_title, dc.course_type,
        dc.dept_name, dc.credits
    HAVING COUNT(*) >= 20
) c;
 
DROP TABLE IF EXISTS uni_mart.student_risk;
CREATE TABLE uni_mart.student_risk STORED AS ORC AS
SELECT
    upper(substr(md5(concat('${hivevar:salt}', cur.student_id)), 1, 10)) AS student_ref,
    cur.program_code, cur.admission_year, t.term_code AS latest_term,
    g.cgpa, g.sgpa, g.avg_attendance_pct, g.courses_failed,
    CASE WHEN g.cgpa < 5.0 OR g.avg_attendance_pct < 65 OR g.courses_failed >= 2
            THEN 'High'
         WHEN g.cgpa < 6.0 OR g.avg_attendance_pct < 75 OR g.courses_failed = 1
            THEN 'Medium'
         ELSE 'Low' END AS risk_tier
FROM (
    SELECT x.*, ds.student_id,
        row_number() OVER (PARTITION BY ds.student_id ORDER BY x.term_key DESC) AS rn
    FROM uni_dwh.fact_term_gpa x
    JOIN uni_dwh.dim_student ds ON x.student_key = ds.student_key
) g
JOIN uni_dwh.dim_student cur
    ON g.student_id = cur.student_id AND cur.is_current = TRUE AND cur.status = 'Active'
JOIN uni_dwh.dim_term t ON g.term_key = t.term_key
WHERE g.rn = 1;
 
DROP TABLE IF EXISTS uni_mart.attendance_vs_grade;
CREATE TABLE uni_mart.attendance_vs_grade STORED AS ORC AS
SELECT
    CASE WHEN attendance_pct < 60 THEN '1: below 60%'
         WHEN attendance_pct < 75 THEN '2: 60 to 74%'
         WHEN attendance_pct < 85 THEN '3: 75 to 84%'
         ELSE '4: 85% and above' END AS attendance_band,
    COUNT(*) AS enrollments,
    ROUND(AVG(final_marks), 2) AS avg_marks,
    ROUND(100 * SUM(CASE WHEN is_pass THEN 1 ELSE 0 END) / COUNT(*), 2) AS pass_rate_pct
FROM uni_dwh.fact_enrollment_outcome
WHERE is_withdrawn = FALSE AND attendance_pct IS NOT NULL
GROUP BY CASE WHEN attendance_pct < 60 THEN '1: below 60%'
         WHEN attendance_pct < 75 THEN '2: 60 to 74%'
         WHEN attendance_pct < 85 THEN '3: 75 to 84%'
         ELSE '4: 85% and above' END;
 
DROP TABLE IF EXISTS uni_mart.cohort_progression;
CREATE TABLE uni_mart.cohort_progression STORED AS ORC AS
SELECT
    ds.admission_year, t.term_key, t.term_code, t.term_seq,
    COUNT(DISTINCT ds.student_id) AS students_active,
    ROUND(AVG(g.cgpa), 2) AS avg_cgpa,
    ROUND(AVG(g.avg_attendance_pct), 2) AS avg_attendance_pct,
    SUM(CASE WHEN g.is_at_risk THEN 1 ELSE 0 END) AS at_risk_students
FROM uni_dwh.fact_term_gpa g
JOIN uni_dwh.dim_student ds ON g.student_key = ds.student_key
JOIN uni_dwh.dim_term t ON g.term_key = t.term_key
GROUP BY ds.admission_year, t.term_key, t.term_code, t.term_seq;
