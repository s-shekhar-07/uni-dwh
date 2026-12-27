DROP TABLE IF EXISTS uni_stg.students;
CREATE TABLE uni_stg.students STORED AS ORC AS
SELECT
    student_id, full_name, gender, dob, admission_year, program_code,
    scholarship_status, home_state, status, email, eff_date
FROM (
    SELECT
        trim(student_id) AS student_id,
        initcap(lower(trim(full_name))) AS full_name,
        CASE WHEN upper(trim(gender)) IN ('M', 'MALE') THEN 'Male'
             WHEN upper(trim(gender)) IN ('F', 'FEMALE') THEN 'Female'
             ELSE 'Other' END AS gender,
        CASE WHEN dob RLIKE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN CAST(dob AS DATE)
             WHEN dob RLIKE '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
                 THEN CAST(concat(substr(dob, 7, 4), '-', substr(dob, 4, 2), '-',
                     substr(dob, 1, 2)) AS DATE)
        END AS dob,
        CAST(admission_year AS INT) AS admission_year,
        upper(trim(program_code)) AS program_code,
        trim(scholarship_status) AS scholarship_status,
        trim(home_state) AS home_state,
        trim(status) AS status,
        nullif(lower(trim(email)), '') AS email,
        CAST(last_updated AS DATE) AS eff_date,
        row_number() OVER (PARTITION BY trim(student_id)
            ORDER BY last_updated DESC) AS rn
    FROM uni_raw.sis_students
    WHERE load_date = '${hivevar:load_date}'
) t
WHERE rn = 1;
