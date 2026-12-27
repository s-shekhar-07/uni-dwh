INSERT INTO TABLE uni_dwh.dq_results
SELECT '${hivevar:run_id}', check_name, severity, violations, current_timestamp()
FROM (
    SELECT 'FACT_GRAIN_DUPLICATE_ENROLLMENT' AS check_name, 'ERROR' AS severity,
        COUNT(*) AS violations
    FROM (SELECT enrollment_id FROM uni_dwh.fact_enrollment_outcome
        GROUP BY enrollment_id HAVING COUNT(*) > 1) x
    UNION ALL
    SELECT 'ENROLLMENT_MISSING_FROM_FACT', 'ERROR', COUNT(*)
    FROM uni_stg.enrollments e
    LEFT JOIN uni_dwh.fact_enrollment_outcome f ON e.enrollment_id = f.enrollment_id
    WHERE f.enrollment_id IS NULL
    UNION ALL
    SELECT 'SCD2_NOT_EXACTLY_ONE_CURRENT_ROW', 'ERROR', COUNT(*)
    FROM (SELECT student_id FROM uni_dwh.dim_student
        GROUP BY student_id
        HAVING SUM(CASE WHEN is_current THEN 1 ELSE 0 END) <> 1) x
    UNION ALL
    SELECT 'SCD2_OVERLAPPING_VERSIONS', 'ERROR', COUNT(*)
    FROM uni_dwh.dim_student a
    JOIN uni_dwh.dim_student b
        ON a.student_id = b.student_id AND a.student_key < b.student_key
        AND a.effective_from < b.effective_to AND b.effective_from < a.effective_to
    UNION ALL
    SELECT 'FACT_UNKNOWN_STUDENT_KEY', 'WARN', COUNT(*)
    FROM uni_dwh.fact_enrollment_outcome WHERE student_key = -1
    UNION ALL
    SELECT 'FACT_UNKNOWN_COURSE_KEY', 'WARN', COUNT(*)
    FROM uni_dwh.fact_enrollment_outcome WHERE course_key = -1
    UNION ALL
    SELECT 'FACT_ORPHAN_COURSE_FK', 'ERROR', COUNT(*)
    FROM uni_dwh.fact_enrollment_outcome f
    LEFT JOIN uni_dwh.dim_course d ON f.course_key = d.course_key
    WHERE d.course_key IS NULL
    UNION ALL
    SELECT 'MARKS_OUT_OF_RANGE', 'ERROR', COUNT(*)
    FROM uni_dwh.fact_enrollment_outcome
    WHERE final_marks < 0 OR final_marks > 100
    UNION ALL
    SELECT 'ATTENDANCE_PCT_OUT_OF_RANGE', 'ERROR', COUNT(*)
    FROM uni_dwh.fact_enrollment_outcome
    WHERE attendance_pct < 0 OR attendance_pct > 100
    UNION ALL
    SELECT 'GRADE_POINTS_OUT_OF_RANGE', 'ERROR', COUNT(*)
    FROM uni_dwh.fact_enrollment_outcome
    WHERE grade_points < 0 OR grade_points > 10
    UNION ALL
    SELECT 'FINAL_MARKS_VS_ASSESSMENTS_MISMATCH', 'WARN', COUNT(*)
    FROM (
        SELECT offering_id, student_key, SUM(weighted_points) AS wp
        FROM uni_dwh.fact_assessment_score
        GROUP BY offering_id, student_key
    ) a
    JOIN uni_dwh.fact_enrollment_outcome f
        ON a.offering_id = f.offering_id AND a.student_key = f.student_key
    WHERE f.is_withdrawn = FALSE AND abs(a.wp - f.final_marks) > 0.6
    UNION ALL
    SELECT 'REJECTED_ROWS_THIS_LOAD', 'WARN', COUNT(*)
    FROM uni_stg.dq_rejects WHERE load_date = '${hivevar:load_date}'
) c;
