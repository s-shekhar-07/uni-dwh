MERGE INTO uni_dwh.dim_student AS t
USING (
    SELECT s.student_id AS merge_key, s.*,
        CASE WHEN d.student_id IS NULL
            THEN CAST(concat(CAST(s.admission_year AS STRING), '-07-01') AS DATE)
            ELSE s.eff_date END AS eff_from
    FROM uni_stg.students s
    LEFT JOIN uni_dwh.dim_student d
        ON s.student_id = d.student_id AND d.is_current = TRUE
    UNION ALL
    SELECT CAST(NULL AS STRING) AS merge_key, s.*, s.eff_date AS eff_from
    FROM uni_stg.students s
    JOIN uni_dwh.dim_student d
        ON s.student_id = d.student_id AND d.is_current = TRUE
    WHERE s.program_code <> d.program_code OR s.status <> d.status
) AS src
ON t.student_id = src.merge_key AND t.is_current = TRUE
WHEN MATCHED AND (t.program_code <> src.program_code OR t.status <> src.status) THEN
    UPDATE SET is_current = FALSE, effective_to = src.eff_date
WHEN NOT MATCHED THEN
    INSERT VALUES (
        make_key(concat_ws('|', src.student_id, CAST(src.eff_from AS STRING))),
        src.student_id, src.full_name, src.gender, year(src.dob), src.admission_year,
        src.program_code, src.scholarship_status, src.home_state, src.status,
        src.eff_from, DATE '9999-12-31', TRUE
    );
