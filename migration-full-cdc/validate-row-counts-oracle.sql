-- Row count check for the Oracle source (demo_hr schema)
-- Run with: sqlplus demo_hr/<password>@//localhost:1521/XEPDB1 @validate-row-counts-oracle.sql

SELECT 'EMPLOYEES' AS table_name, COUNT(*) AS row_count FROM demo_hr.employees
UNION ALL SELECT 'DEPARTMENTS', COUNT(*) FROM demo_hr.departments
UNION ALL SELECT 'JOBS', COUNT(*) FROM demo_hr.jobs
UNION ALL SELECT 'LOCATIONS', COUNT(*) FROM demo_hr.locations
UNION ALL SELECT 'COUNTRIES', COUNT(*) FROM demo_hr.countries
UNION ALL SELECT 'REGIONS', COUNT(*) FROM demo_hr.regions
UNION ALL SELECT 'JOB_HISTORY', COUNT(*) FROM demo_hr.job_history
UNION ALL SELECT 'SALARY_HISTORY', COUNT(*) FROM demo_hr.salary_history
UNION ALL SELECT 'AUDIT_LOG', COUNT(*) FROM demo_hr.audit_log
UNION ALL SELECT 'INVENTORY', COUNT(*) FROM demo_hr.inventory
UNION ALL SELECT 'INVENTORY_AUDIT', COUNT(*) FROM demo_hr.inventory_audit
UNION ALL SELECT 'PRICE_HISTORY', COUNT(*) FROM demo_hr.price_history
UNION ALL SELECT 'REVIEW_HISTORY', COUNT(*) FROM demo_hr.review_history
ORDER BY table_name;
