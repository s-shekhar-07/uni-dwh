DROP TABLE IF EXISTS uni_stg.departments;
CREATE TABLE uni_stg.departments STORED AS ORC AS
SELECT
    upper(trim(dept_code)) AS dept_code,
    trim(dept_name) AS dept_name,
    trim(faculty_name) AS faculty_name
FROM uni_raw.sis_departments
WHERE load_date = (SELECT MAX(load_date) FROM uni_raw.sis_departments);
 
DROP TABLE IF EXISTS uni_stg.programs;
CREATE TABLE uni_stg.programs STORED AS ORC AS
SELECT
    upper(trim(program_code)) AS program_code,
    trim(program_name) AS program_name,
    upper(trim(dept_code)) AS dept_code,
    trim(degree_level) AS degree_level,
    CAST(duration_years AS INT) AS duration_years
FROM uni_raw.sis_programs
WHERE load_date = (SELECT MAX(load_date) FROM uni_raw.sis_programs);
 
DROP TABLE IF EXISTS uni_stg.courses;
CREATE TABLE uni_stg.courses STORED AS ORC AS
SELECT
    upper(trim(course_code)) AS course_code,
    trim(course_title) AS course_title,
    upper(trim(dept_code)) AS dept_code,
    CAST(credits AS INT) AS credits,
    trim(course_type) AS course_type
FROM uni_raw.erp_courses
WHERE load_date = (SELECT MAX(load_date) FROM uni_raw.erp_courses);
 
DROP TABLE IF EXISTS uni_stg.instructors;
CREATE TABLE uni_stg.instructors STORED AS ORC AS
SELECT
    trim(instructor_id) AS instructor_id,
    initcap(trim(full_name)) AS full_name,
    upper(trim(dept_code)) AS dept_code,
    trim(designation) AS designation,
    CAST(hire_date AS DATE) AS hire_date
FROM uni_raw.erp_instructors
WHERE load_date = (SELECT MAX(load_date) FROM uni_raw.erp_instructors);
 
DROP TABLE IF EXISTS uni_stg.terms;
CREATE TABLE uni_stg.terms STORED AS ORC AS
SELECT
    upper(trim(term_code)) AS term_code,
    trim(term_name) AS term_name,
    trim(academic_year) AS academic_year,
    CAST(start_date AS DATE) AS start_date,
    CAST(end_date AS DATE) AS end_date
FROM uni_raw.ref_terms
WHERE load_date = (SELECT MAX(load_date) FROM uni_raw.ref_terms);
