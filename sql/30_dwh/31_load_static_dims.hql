INSERT OVERWRITE TABLE uni_dwh.dim_date
SELECT
    CAST(date_format(d, 'yyyyMMdd') AS INT), d, dayofweek(d), date_format(d, 'EEEE'),
    day(d), month(d), date_format(d, 'MMMM'), quarter(d), year(d), weekofyear(d),
    (dayofweek(d) IN (1, 7))
FROM (
    SELECT date_add(DATE '2019-01-01', pe.i) AS d
    FROM (SELECT posexplode(split(space(4382), ' ')) AS (i, x)) pe
) t;
 
INSERT OVERWRITE TABLE uni_dwh.dim_grade
SELECT * FROM (
    SELECT stack(9,
        1, 'O', 10, TRUE, 'Outstanding',
        2, 'A+', 9, TRUE, 'Excellent',
        3, 'A', 8, TRUE, 'Very Good',
        4, 'B+', 7, TRUE, 'Good',
        5, 'B', 6, TRUE, 'Above Average',
        6, 'C', 5, TRUE, 'Average',
        7, 'F', 0, FALSE, 'Fail',
        8, 'W', 0, FALSE, 'Withdrawn',
        -1, 'UNK', 0, FALSE, 'Unknown'
    ) AS (grade_key, letter_grade, grade_points, pass_flag, performance_band)
) g;
 
INSERT OVERWRITE TABLE uni_dwh.dim_assessment_type
SELECT * FROM (
    SELECT stack(6,
        1, 'Quiz 1', 'Continuous',
        2, 'Quiz 2', 'Continuous',
        3, 'Assignment', 'Continuous',
        4, 'Midterm', 'Continuous',
        5, 'Project', 'Continuous',
        6, 'Final Exam', 'Terminal'
    ) AS (type_key, type_name, category)
) a;
 
INSERT OVERWRITE TABLE uni_dwh.dim_attendance_status
SELECT * FROM (
    SELECT stack(4,
        1, 'P', 'Present', TRUE, TRUE,
        2, 'L', 'Late', TRUE, TRUE,
        3, 'A', 'Absent', FALSE, TRUE,
        4, 'E', 'Excused', FALSE, FALSE
    ) AS (status_key, status_code, status_name, counts_as_attended, in_denominator)
) s;
