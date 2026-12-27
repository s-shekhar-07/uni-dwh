-- Q1: pass rate by academic year, faculty and department, with subtotals
SELECT dt.academic_year, dc.faculty_name, dc.dept_name,
    COUNT(*) AS enrollments,
    ROUND(100 * SUM(CASE WHEN f.is_pass THEN 1 ELSE 0 END)
        / SUM(CASE WHEN f.is_withdrawn THEN 0 ELSE 1 END), 2) AS pass_rate_pct
FROM uni_dwh.fact_enrollment_outcome f
JOIN uni_dwh.dim_term dt ON f.term_key = dt.term_key
JOIN uni_dwh.dim_course dc ON f.course_key = dc.course_key
GROUP BY dt.academic_year, dc.faculty_name, dc.dept_name WITH ROLLUP;
 
-- Q2: three hardest courses per department in the latest term
SELECT dept_name, course_code, course_title, enrollments, fail_or_withdraw_pct
FROM (
    SELECT cd.*, row_number() OVER (PARTITION BY dept_name
        ORDER BY fail_or_withdraw_pct DESC) AS rn
    FROM uni_mart.course_difficulty cd
    WHERE term_code = '2025-ODD'
) x
WHERE rn <= 3
ORDER BY dept_name, rn;
 
-- Q3: university pass rate and change from the previous term
SELECT term_code, pass_rate_pct,
    ROUND(pass_rate_pct - LAG(pass_rate_pct) OVER (ORDER BY term_key), 2) AS change_pts
FROM (
    SELECT t.term_key, t.term_code,
        ROUND(100 * SUM(CASE WHEN f.is_pass THEN 1 ELSE 0 END)
            / SUM(CASE WHEN f.is_withdrawn THEN 0 ELSE 1 END), 2) AS pass_rate_pct
    FROM uni_dwh.fact_enrollment_outcome f
    JOIN uni_dwh.dim_term t ON f.term_key = t.term_key
    GROUP BY t.term_key, t.term_code
) x
ORDER BY term_key;
 
-- Q4: does attendance predict marks? correlation and bands
SELECT ROUND(corr(attendance_pct, final_marks), 3) AS corr_attendance_marks
FROM uni_dwh.fact_enrollment_outcome
WHERE is_withdrawn = FALSE;
SELECT * FROM uni_mart.attendance_vs_grade ORDER BY attendance_band;
 
-- Q5: marks quartiles by department
SELECT dc.dept_name,
    percentile_approx(f.final_marks, array(0.25, 0.5, 0.75)) AS q1_median_q3
FROM uni_dwh.fact_enrollment_outcome f
JOIN uni_dwh.dim_course dc ON f.course_key = dc.course_key
WHERE f.is_withdrawn = FALSE
GROUP BY dc.dept_name;
 
-- Q6: students whose SGPA fell in each of the last two terms
SELECT student_key, term_key, sgpa
FROM (
    SELECT student_key, term_key, sgpa,
        LAG(sgpa, 1) OVER (PARTITION BY student_key ORDER BY term_key) AS prev1,
        LAG(sgpa, 2) OVER (PARTITION BY student_key ORDER BY term_key) AS prev2
    FROM uni_dwh.fact_term_gpa
) x
WHERE sgpa < prev1 AND prev1 < prev2;
 
-- Q7: late submissions and scores
SELECT is_late, COUNT(*) AS submissions, ROUND(AVG(pct_score), 2) AS avg_pct_score
FROM uni_dwh.fact_assessment_score
GROUP BY is_late;
