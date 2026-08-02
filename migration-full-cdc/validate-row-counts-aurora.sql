-- Row count check for the Aurora PostgreSQL target (demo_hr schema)
-- Run with: psql -h localhost -p 5433 -U postgres -d demodb -f validate-row-counts-aurora.sql

SELECT 'employees' AS table_name, COUNT(*) AS row_count FROM demo_hr.employees
UNION ALL SELECT 'departments', COUNT(*) FROM demo_hr.departments
UNION ALL SELECT 'jobs', COUNT(*) FROM demo_hr.jobs
UNION ALL SELECT 'locations', COUNT(*) FROM demo_hr.locations
UNION ALL SELECT 'countries', COUNT(*) FROM demo_hr.countries
UNION ALL SELECT 'regions', COUNT(*) FROM demo_hr.regions
UNION ALL SELECT 'job_history', COUNT(*) FROM demo_hr.job_history
UNION ALL SELECT 'salary_history', COUNT(*) FROM demo_hr.salary_history
UNION ALL SELECT 'audit_log', COUNT(*) FROM demo_hr.audit_log
UNION ALL SELECT 'inventory', COUNT(*) FROM demo_hr.inventory
UNION ALL SELECT 'inventory_audit', COUNT(*) FROM demo_hr.inventory_audit
UNION ALL SELECT 'price_history', COUNT(*) FROM demo_hr.price_history
UNION ALL SELECT 'review_history', COUNT(*) FROM demo_hr.review_history
ORDER BY table_name;
