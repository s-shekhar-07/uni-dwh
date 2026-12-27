CREATE DATABASE IF NOT EXISTS uni_perf;
 
DROP TABLE IF EXISTS uni_perf.att_text;
CREATE TABLE uni_perf.att_text STORED AS TEXTFILE AS
SELECT * FROM uni_dwh.fact_attendance;
 
DROP TABLE IF EXISTS uni_perf.att_orc_flat;
CREATE TABLE uni_perf.att_orc_flat STORED AS ORC AS
SELECT * FROM uni_dwh.fact_attendance;
 
-- same question against three layouts
SELECT COUNT(*), SUM(is_present) FROM uni_perf.att_text WHERE term_key = 20242;
SELECT COUNT(*), SUM(is_present) FROM uni_perf.att_orc_flat WHERE term_key = 20242;
SELECT COUNT(*), SUM(is_present) FROM uni_dwh.fact_attendance WHERE term_key = 20242;
 
EXPLAIN SELECT COUNT(*) FROM uni_dwh.fact_attendance WHERE term_key = 20242;
 
ANALYZE TABLE uni_dwh.fact_enrollment_outcome PARTITION (term_key) COMPUTE STATISTICS;
ANALYZE TABLE uni_dwh.fact_enrollment_outcome PARTITION (term_key)
    COMPUTE STATISTICS FOR COLUMNS;
 
SET hive.vectorized.execution.enabled=false;
SELECT dt.term_code, AVG(f.final_marks) FROM uni_dwh.fact_enrollment_outcome f
JOIN uni_dwh.dim_term dt ON f.term_key = dt.term_key GROUP BY dt.term_code;
SET hive.vectorized.execution.enabled=true;
SELECT dt.term_code, AVG(f.final_marks) FROM uni_dwh.fact_enrollment_outcome f
JOIN uni_dwh.dim_term dt ON f.term_key = dt.term_key GROUP BY dt.term_code;
 
SET hive.auto.convert.join=false;
SELECT dc.dept_name, COUNT(*) FROM uni_dwh.fact_attendance a
JOIN uni_dwh.dim_course dc ON a.course_key = dc.course_key GROUP BY dc.dept_name;
SET hive.auto.convert.join=true;
SELECT dc.dept_name, COUNT(*) FROM uni_dwh.fact_attendance a
JOIN uni_dwh.dim_course dc ON a.course_key = dc.course_key GROUP BY dc.dept_name;
