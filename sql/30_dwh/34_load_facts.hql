INSERT OVERWRITE TABLE uni_dwh.fact_enrollment_outcome PARTITION (term_key)
SELECT
    e.enrollment_id, e.offering_id, o.section,
    COALESCE(ds.student_key, -1),
    COALESCE(dc.course_key, -1),
    COALESCE(di.instructor_key, -1),
    COALESCE(dp.program_key, -1),
    COALESCE(dg.grade_key, -1),
    dc.credits,
    CASE WHEN COALESCE(g.grade_points, 0) > 0 THEN dc.credits ELSE 0 END,
    g.final_marks, g.grade_points, sc.avg_pct,
    a.sessions_total, a.sessions_attended, a.attendance_pct,
    (COALESCE(g.grade_points, 0) > 0),
    (e.status = 'Withdrawn'),
    dt.term_key
FROM uni_stg.enrollments e
JOIN uni_stg.offerings o ON e.offering_id = o.offering_id
JOIN uni_dwh.dim_term dt ON o.term_code = dt.term_code
LEFT JOIN uni_dwh.dim_course dc ON o.course_code = dc.course_code
LEFT JOIN uni_dwh.dim_instructor di ON o.instructor_id = di.instructor_id
LEFT JOIN uni_dwh.dim_student ds
    ON e.student_id = ds.student_id
    AND dt.start_date >= ds.effective_from AND dt.start_date < ds.effective_to
LEFT JOIN uni_dwh.dim_program dp ON ds.program_code = dp.program_code
LEFT JOIN uni_stg.grades g ON e.enrollment_id = g.enrollment_id
LEFT JOIN uni_dwh.dim_grade dg ON COALESCE(g.letter_grade, 'W') = dg.letter_grade
LEFT JOIN uni_stg.score_summary sc
    ON e.offering_id = sc.offering_id AND e.student_id = sc.student_id
LEFT JOIN uni_stg.att_summary a
    ON e.offering_id = a.offering_id AND e.student_id = a.student_id;
 
INSERT OVERWRITE TABLE uni_dwh.fact_assessment_score PARTITION (term_key)
SELECT
    s.assessment_id, s.offering_id,
    COALESCE(ds.student_key, -1),
    COALESCE(dc.course_key, -1),
    COALESCE(di.instructor_key, -1),
    dat.type_key,
    CAST(date_format(s.due_date, 'yyyyMMdd') AS INT),
    CAST(date_format(s.submitted_date, 'yyyyMMdd') AS INT),
    s.marks_obtained, s.max_marks, s.weight_pct, s.pct_score,
    CAST(s.weight_pct * s.marks_obtained / s.max_marks AS DECIMAL(6,3)),
    s.days_late, s.is_late,
    dt.term_key
FROM uni_stg.assessment_scores s
JOIN uni_stg.offerings o ON s.offering_id = o.offering_id
JOIN uni_dwh.dim_term dt ON o.term_code = dt.term_code
JOIN uni_dwh.dim_assessment_type dat ON s.assessment_type = dat.type_name
LEFT JOIN uni_dwh.dim_course dc ON o.course_code = dc.course_code
LEFT JOIN uni_dwh.dim_instructor di ON o.instructor_id = di.instructor_id
LEFT JOIN uni_dwh.dim_student ds
    ON s.student_id = ds.student_id
    AND dt.start_date >= ds.effective_from AND dt.start_date < ds.effective_to;
 
INSERT OVERWRITE TABLE uni_dwh.fact_attendance PARTITION (term_key)
SELECT
    r.session_id, ses.session_type,
    COALESCE(ds.student_key, -1),
    COALESCE(dc.course_key, -1),
    COALESCE(di.instructor_key, -1),
    CAST(date_format(ses.session_date, 'yyyyMMdd') AS INT),
    dst.status_key,
    CASE WHEN r.status IN ('P', 'L') THEN 1 ELSE 0 END,
    CASE WHEN r.status = 'L' THEN 1 ELSE 0 END,
    CASE WHEN r.status = 'E' THEN 1 ELSE 0 END,
    dt.term_key
FROM uni_stg.att_records r
JOIN uni_stg.att_sessions ses ON r.session_id = ses.session_id
JOIN uni_stg.offerings o ON ses.offering_id = o.offering_id
JOIN uni_dwh.dim_term dt ON o.term_code = dt.term_code
JOIN uni_dwh.dim_attendance_status dst ON r.status = dst.status_code
LEFT JOIN uni_dwh.dim_course dc ON o.course_code = dc.course_code
LEFT JOIN uni_dwh.dim_instructor di ON o.instructor_id = di.instructor_id
LEFT JOIN uni_dwh.dim_student ds
    ON r.student_id = ds.student_id
    AND dt.start_date >= ds.effective_from AND dt.start_date < ds.effective_to;
 
INSERT OVERWRITE TABLE uni_dwh.fact_term_gpa PARTITION (term_key)
SELECT
    student_key, program_key, courses_taken, courses_failed,
    credits_attempted, credits_earned,
    CAST(term_gp / NULLIF(term_cr, 0) AS DECIMAL(4,2)) AS sgpa,
    CAST(SUM(term_gp) OVER w / NULLIF(SUM(term_cr) OVER w, 0) AS DECIMAL(4,2)) AS cgpa,
    SUM(credits_earned) OVER w AS cum_credits_earned,
    avg_attendance_pct,
    CASE WHEN SUM(term_gp) OVER w / NULLIF(SUM(term_cr) OVER w, 0) >= 8.5
            THEN 'Distinction'
         WHEN SUM(term_gp) OVER w / NULLIF(SUM(term_cr) OVER w, 0) >= 5.0
            THEN 'Good Standing'
         ELSE 'Academic Probation' END AS academic_standing,
    (SUM(term_gp) OVER w / NULLIF(SUM(term_cr) OVER w, 0) < 5.5
        OR avg_attendance_pct < 75 OR courses_failed >= 1) AS is_at_risk,
    term_key
FROM (
    SELECT
        ds.student_id, f.term_key,
        MAX(f.student_key) AS student_key,
        MAX(f.program_key) AS program_key,
        SUM(CASE WHEN f.is_withdrawn THEN 0 ELSE 1 END) AS courses_taken,
        SUM(CASE WHEN f.is_withdrawn = FALSE AND f.is_pass = FALSE THEN 1 ELSE 0 END)
            AS courses_failed,
        SUM(CASE WHEN f.is_withdrawn THEN 0 ELSE f.credits_attempted END)
            AS credits_attempted,
        SUM(f.credits_earned) AS credits_earned,
        SUM(CASE WHEN f.is_withdrawn THEN 0
            ELSE f.grade_points * f.credits_attempted END) AS term_gp,
        SUM(CASE WHEN f.is_withdrawn THEN 0 ELSE f.credits_attempted END) AS term_cr,
        CAST(AVG(f.attendance_pct) AS DECIMAL(5,2)) AS avg_attendance_pct
    FROM uni_dwh.fact_enrollment_outcome f
    JOIN uni_dwh.dim_student ds ON f.student_key = ds.student_key
    GROUP BY ds.student_id, f.term_key
) x
WINDOW w AS (PARTITION BY student_id ORDER BY term_key
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW);
