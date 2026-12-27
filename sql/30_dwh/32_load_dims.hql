INSERT OVERWRITE TABLE uni_dwh.dim_term
SELECT
    CAST(substr(term_code, 1, 4) AS INT) * 10
        + CASE WHEN term_code LIKE '%EVEN' THEN 1 ELSE 2 END AS term_key,
    term_code, term_name, academic_year,
    CASE WHEN term_code LIKE '%EVEN' THEN 'Even' ELSE 'Odd' END AS semester_type,
    start_date, end_date,
    row_number() OVER (ORDER BY start_date) AS term_seq
FROM uni_stg.terms;
 
INSERT OVERWRITE TABLE uni_dwh.dim_program
SELECT make_key(p.program_code), p.program_code, p.program_name, p.degree_level,
    p.duration_years, p.dept_code, d.dept_name, d.faculty_name
FROM uni_stg.programs p
JOIN uni_stg.departments d ON p.dept_code = d.dept_code
UNION ALL
SELECT -1, 'UNK', 'Unknown', 'Unknown', 0, 'UNK', 'Unknown', 'Unknown';
 
INSERT OVERWRITE TABLE uni_dwh.dim_course
SELECT make_key(c.course_code), c.course_code, c.course_title, c.credits,
    c.course_type, c.dept_code, d.dept_name, d.faculty_name
FROM uni_stg.courses c
JOIN uni_stg.departments d ON c.dept_code = d.dept_code
UNION ALL
SELECT -1, 'UNK', 'Unknown', 0, 'Unknown', 'UNK', 'Unknown', 'Unknown';
 
INSERT OVERWRITE TABLE uni_dwh.dim_instructor
SELECT make_key(i.instructor_id), i.instructor_id, i.full_name, d.dept_name,
    i.designation, i.hire_date
FROM uni_stg.instructors i
JOIN uni_stg.departments d ON i.dept_code = d.dept_code
UNION ALL
SELECT -1, 'UNK', 'Unknown', 'Unknown', 'Unknown', CAST(NULL AS DATE);
