-- ------------ Write DROP-TRIGGER-stage scripts -----------

DROP TRIGGER IF EXISTS secure_employees
ON demo_hr.employees;

DROP TRIGGER IF EXISTS update_job_history
ON demo_hr.employees;

-- ------------ Write DROP-FUNCTION-stage scripts -----------

DROP ROUTINE IF EXISTS demo_hr.audit_log_pkg$extract_table_name(IN TEXT);

DROP ROUTINE IF EXISTS demo_hr.audit_log_pkg$get_user_actions(IN TEXT, IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.hr_analytics_pkg$get_department_stats(IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.hr_analytics_pkg$get_grade_description(IN TEXT);

DROP ROUTINE IF EXISTS demo_hr.hr_compensation_pkg$calculate_bonus(IN TEXT, IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.hr_compensation_pkg$get_employee_compensation(IN DOUBLE PRECISION, OUT DOUBLE PRECISION, OUT DOUBLE PRECISION, OUT TEXT);

DROP ROUTINE IF EXISTS demo_hr.inventory_pkg$get_low_stock_products(IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.secure_employees$employees();

DROP ROUTINE IF EXISTS demo_hr.update_job_history$employees();

-- ------------ Write DROP-PROCEDURE-stage scripts -----------

DROP ROUTINE IF EXISTS demo_hr.add_job_history(IN DOUBLE PRECISION, IN TIMESTAMP WITHOUT TIME ZONE, IN TIMESTAMP WITHOUT TIME ZONE, IN TEXT, IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.audit_log_pkg$log_action(IN TEXT, IN TEXT, IN TEXT, IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.audit_log_pkg$purge_old_logs(IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.hr_analytics_pkg$export_table_data(IN TEXT, IN TEXT);

DROP ROUTINE IF EXISTS demo_hr.hr_analytics_pkg$get_employee_summary(IN DOUBLE PRECISION, OUT TEXT, OUT TEXT, OUT DOUBLE PRECISION, OUT DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.hr_compensation_pkg$apply_annual_review(IN DOUBLE PRECISION, IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.hr_compensation_pkg$update_compensation(IN DOUBLE PRECISION, IN TIMESTAMP WITHOUT TIME ZONE, IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.inventory_pkg$batch_update_prices(IN DOUBLE PRECISION);

DROP ROUTINE IF EXISTS demo_hr.inventory_pkg$log_inventory_change();

DROP ROUTINE IF EXISTS demo_hr.inventory_pkg$log_inventory_change();

DROP ROUTINE IF EXISTS demo_hr.inventory_pkg$log_inventory_change$at(INOUT JSON, INOUT JSON);

DROP ROUTINE IF EXISTS demo_hr.inventory_pkg$upsert_inventory(IN DOUBLE PRECISION, IN DOUBLE PRECISION, IN TEXT);

DROP ROUTINE IF EXISTS demo_hr.secure_dml();

-- ------------ Write DROP-FOREIGN-KEY-CONSTRAINT-stage scripts -----------

ALTER TABLE demo_hr.countries DROP CONSTRAINT countr_reg_fk;

ALTER TABLE demo_hr.departments DROP CONSTRAINT dept_loc_fk;

ALTER TABLE demo_hr.departments DROP CONSTRAINT dept_mgr_fk;

ALTER TABLE demo_hr.employees DROP CONSTRAINT emp_dept_fk;

ALTER TABLE demo_hr.employees DROP CONSTRAINT emp_job_fk;

ALTER TABLE demo_hr.employees DROP CONSTRAINT emp_manager_fk;

ALTER TABLE demo_hr.job_history DROP CONSTRAINT jhist_dept_fk;

ALTER TABLE demo_hr.job_history DROP CONSTRAINT jhist_emp_fk;

ALTER TABLE demo_hr.job_history DROP CONSTRAINT jhist_job_fk;

ALTER TABLE demo_hr.locations DROP CONSTRAINT loc_c_id_fk;

-- ------------ Write DROP-CONSTRAINT-stage scripts -----------

ALTER TABLE demo_hr.audit_log DROP CONSTRAINT sys_c0014780;

ALTER TABLE demo_hr.countries DROP CONSTRAINT country_c_id_pk;

ALTER TABLE demo_hr.departments DROP CONSTRAINT dept_id_pk;

ALTER TABLE demo_hr.employees DROP CONSTRAINT emp_email_uk;

ALTER TABLE demo_hr.employees DROP CONSTRAINT emp_emp_id_pk;

ALTER TABLE demo_hr.employees DROP CONSTRAINT emp_salary_min;

ALTER TABLE demo_hr.inventory DROP CONSTRAINT sys_c0014781;

ALTER TABLE demo_hr.inventory_audit DROP CONSTRAINT sys_c0014782;

ALTER TABLE demo_hr.job_history DROP CONSTRAINT jhist_date_interval;

ALTER TABLE demo_hr.job_history DROP CONSTRAINT jhist_emp_id_st_date_pk;

ALTER TABLE demo_hr.jobs DROP CONSTRAINT job_id_pk;

ALTER TABLE demo_hr.locations DROP CONSTRAINT loc_id_pk;

ALTER TABLE demo_hr.price_history DROP CONSTRAINT sys_c0014783;

ALTER TABLE demo_hr.regions DROP CONSTRAINT reg_id_pk;

ALTER TABLE demo_hr.review_history DROP CONSTRAINT sys_c0014779;

ALTER TABLE demo_hr.salary_history DROP CONSTRAINT sys_c0014778;

-- ------------ Write DROP-INDEX-stage scripts -----------

DROP INDEX IF EXISTS demo_hr.dept_location_ix;

DROP INDEX IF EXISTS demo_hr.emp_department_ix;

DROP INDEX IF EXISTS demo_hr.emp_job_ix;

DROP INDEX IF EXISTS demo_hr.emp_manager_ix;

DROP INDEX IF EXISTS demo_hr.emp_name_ix;

DROP INDEX IF EXISTS demo_hr.jhist_department_ix;

DROP INDEX IF EXISTS demo_hr.jhist_employee_ix;

DROP INDEX IF EXISTS demo_hr.jhist_job_ix;

DROP INDEX IF EXISTS demo_hr.loc_city_ix;

DROP INDEX IF EXISTS demo_hr.loc_country_ix;

DROP INDEX IF EXISTS demo_hr.loc_state_province_ix;

-- ------------ Write DROP-VIEW-stage scripts -----------

DROP VIEW IF EXISTS demo_hr.emp_details_view;

-- ------------ Write DROP-TABLE-stage scripts -----------

DROP TABLE IF EXISTS demo_hr.audit_log;

DROP TABLE IF EXISTS demo_hr.countries;

DROP TABLE IF EXISTS demo_hr.departments;

DROP TABLE IF EXISTS demo_hr.employees;

DROP TABLE IF EXISTS demo_hr.inventory;

DROP TABLE IF EXISTS demo_hr.inventory_audit;

DROP TABLE IF EXISTS demo_hr.job_history;

DROP TABLE IF EXISTS demo_hr.jobs;

DROP TABLE IF EXISTS demo_hr.locations;

DROP TABLE IF EXISTS demo_hr.price_history;

DROP TABLE IF EXISTS demo_hr.regions;

DROP TABLE IF EXISTS demo_hr.review_history;

DROP TABLE IF EXISTS demo_hr.salary_history;

-- ------------ Write DROP-TYPE-stage scripts -----------

DROP TYPE IF EXISTS demo_hr.inventory_pkg$product_list$90ad9037$c;

-- ------------ Write DROP-SEQUENCE-stage scripts -----------

DROP SEQUENCE IF EXISTS demo_hr.audit_log_seq;

DROP SEQUENCE IF EXISTS demo_hr.departments_seq;

DROP SEQUENCE IF EXISTS demo_hr.employees_seq;

DROP SEQUENCE IF EXISTS demo_hr.inventory_audit_seq;

DROP SEQUENCE IF EXISTS demo_hr.locations_seq;

DROP SEQUENCE IF EXISTS demo_hr.price_history_seq;

DROP SEQUENCE IF EXISTS demo_hr.review_history_seq;

DROP SEQUENCE IF EXISTS demo_hr.salary_history_seq;

-- ------------ Write DROP-DATABASE-stage scripts -----------

-- ------------ Write CREATE-DATABASE-stage scripts -----------

CREATE SCHEMA IF NOT EXISTS demo_hr;

-- ------------ Write CREATE-SEQUENCE-stage scripts -----------

CREATE SEQUENCE IF NOT EXISTS demo_hr.audit_log_seq
INCREMENT BY 1
START WITH 1
MAXVALUE 9223372036854775807
MINVALUE 1
NO CYCLE
CACHE 20;

CREATE SEQUENCE IF NOT EXISTS demo_hr.departments_seq
INCREMENT BY 10
START WITH 1
MAXVALUE 9990
MINVALUE 1
NO CYCLE
CACHE 1;

CREATE SEQUENCE IF NOT EXISTS demo_hr.employees_seq
INCREMENT BY 1
START WITH 1
MAXVALUE 9223372036854775807
MINVALUE 1
NO CYCLE
CACHE 1;

CREATE SEQUENCE IF NOT EXISTS demo_hr.inventory_audit_seq
INCREMENT BY 1
START WITH 1
MAXVALUE 9223372036854775807
MINVALUE 1
NO CYCLE
CACHE 20;

CREATE SEQUENCE IF NOT EXISTS demo_hr.locations_seq
INCREMENT BY 100
START WITH 1
MAXVALUE 9900
MINVALUE 1
NO CYCLE
CACHE 1;

CREATE SEQUENCE IF NOT EXISTS demo_hr.price_history_seq
INCREMENT BY 1
START WITH 1
MAXVALUE 9223372036854775807
MINVALUE 1
NO CYCLE
CACHE 20;

CREATE SEQUENCE IF NOT EXISTS demo_hr.review_history_seq
INCREMENT BY 1
START WITH 1
MAXVALUE 9223372036854775807
MINVALUE 1
NO CYCLE
CACHE 20;

CREATE SEQUENCE IF NOT EXISTS demo_hr.salary_history_seq
INCREMENT BY 1
START WITH 1
MAXVALUE 9223372036854775807
MINVALUE 1
NO CYCLE
CACHE 20;

-- ------------ Write CREATE-TYPE-stage scripts -----------

CREATE TYPE demo_hr.inventory_pkg$product_list$90ad9037$c AS (
column_value DOUBLE PRECISION
);

-- ------------ Write CREATE-TABLE-stage scripts -----------

CREATE TABLE demo_hr.audit_log(
    log_id NUMERIC NOT NULL,
    table_name CHARACTER VARYING(100),
    action CHARACTER VARYING(20),
    user_name CHARACTER VARYING(100),
    record_id NUMERIC,
    action_date TIMESTAMP(6) WITHOUT TIME ZONE,
    ip_address CHARACTER VARYING(50)
)
        WITH (
        OIDS=FALSE
        );

CREATE TABLE demo_hr.countries(
    country_id CHARACTER(2) NOT NULL,
    country_name CHARACTER VARYING(60),
    region_id NUMERIC
)
        WITH (
        OIDS=FALSE
        );
COMMENT ON TABLE demo_hr.countries
     IS 'country table. References with locations table.';
COMMENT ON COLUMN demo_hr.countries.country_id
     IS 'Primary key of countries table.';
COMMENT ON COLUMN demo_hr.countries.country_name
     IS 'Country name';
COMMENT ON COLUMN demo_hr.countries.region_id
     IS 'Region ID for the country. Foreign key to region_id column in the departments table.';

CREATE TABLE demo_hr.departments(
    department_id INTEGER NOT NULL,
    department_name CHARACTER VARYING(30) NOT NULL,
    manager_id INTEGER,
    location_id INTEGER
)
        WITH (
        OIDS=FALSE
        );
COMMENT ON TABLE demo_hr.departments
     IS 'Departments table that shows details of departments where employees
work. references with locations, employees, and job_history tables.';
COMMENT ON COLUMN demo_hr.departments.department_id
     IS 'Primary key column of departments table.';
COMMENT ON COLUMN demo_hr.departments.department_name
     IS 'A not null column that shows name of a department. Administration,
Marketing, Purchasing, Human Resources, Shipping, IT, Executive, Public
Relations, Sales, Finance, and Accounting. ';
COMMENT ON COLUMN demo_hr.departments.manager_id
     IS 'Manager_id of a department. Foreign key to employee_id column of employees table. The manager_id column of the employee table references this column.';
COMMENT ON COLUMN demo_hr.departments.location_id
     IS 'Location id where a department is located. Foreign key to location_id column of locations table.';

CREATE TABLE demo_hr.employees(
    employee_id INTEGER NOT NULL,
    first_name CHARACTER VARYING(20),
    last_name CHARACTER VARYING(25) NOT NULL,
    email CHARACTER VARYING(25) NOT NULL,
    phone_number CHARACTER VARYING(20),
    hire_date TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL,
    job_id CHARACTER VARYING(10) NOT NULL,
    salary DOUBLE PRECISION,
    commission_pct DOUBLE PRECISION,
    manager_id INTEGER,
    department_id INTEGER,
    status CHARACTER VARYING(20) DEFAULT 'ACTIVE'
)
        WITH (
        OIDS=FALSE
        );
COMMENT ON TABLE demo_hr.employees
     IS 'employees table. References with departments,
jobs, job_history tables. Contains a self reference.';
COMMENT ON COLUMN demo_hr.employees.employee_id
     IS 'Primary key of employees table.';
COMMENT ON COLUMN demo_hr.employees.first_name
     IS 'First name of the employee. A not null column.';
COMMENT ON COLUMN demo_hr.employees.last_name
     IS 'Last name of the employee. A not null column.';
COMMENT ON COLUMN demo_hr.employees.email
     IS 'Email id of the employee';
COMMENT ON COLUMN demo_hr.employees.phone_number
     IS 'Phone number of the employee; includes country code and area code';
COMMENT ON COLUMN demo_hr.employees.hire_date
     IS 'Date when the employee started on this job. A not null column.';
COMMENT ON COLUMN demo_hr.employees.job_id
     IS 'Current job of the employee; foreign key to job_id column of the
jobs table. A not null column.';
COMMENT ON COLUMN demo_hr.employees.salary
     IS 'Monthly salary of the employee. Must be greater
than zero (enforced by constraint emp_salary_min)';
COMMENT ON COLUMN demo_hr.employees.commission_pct
     IS 'Commission percentage of the employee; Only employees in sales
department elgible for commission percentage';
COMMENT ON COLUMN demo_hr.employees.manager_id
     IS 'Manager id of the employee; has same domain as manager_id in
departments table. Foreign key to employee_id column of employees table.
(useful for reflexive joins and CONNECT BY query)';
COMMENT ON COLUMN demo_hr.employees.department_id
     IS 'Department id where employee works; foreign key to department_id
column of the departments table';

CREATE TABLE demo_hr.inventory(
    product_id NUMERIC NOT NULL,
    product_name CHARACTER VARYING(100),
    quantity NUMERIC,
    price DOUBLE PRECISION,
    location CHARACTER VARYING(50),
    reorder_level NUMERIC,
    last_updated TIMESTAMP(0) WITHOUT TIME ZONE,
    created_date TIMESTAMP(0) WITHOUT TIME ZONE,
    price_updated TIMESTAMP(0) WITHOUT TIME ZONE
)
        WITH (
        OIDS=FALSE
        );

CREATE TABLE demo_hr.inventory_audit(
    audit_id NUMERIC NOT NULL,
    product_id NUMERIC,
    old_quantity NUMERIC,
    new_quantity NUMERIC,
    change_date TIMESTAMP(0) WITHOUT TIME ZONE
)
        WITH (
        OIDS=FALSE
        );

CREATE TABLE demo_hr.job_history(
    employee_id INTEGER NOT NULL,
    start_date TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL,
    end_date TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL,
    job_id CHARACTER VARYING(10) NOT NULL,
    department_id INTEGER
)
        WITH (
        OIDS=FALSE
        );
COMMENT ON TABLE demo_hr.job_history
     IS 'Table that stores job history of the employees. If an employee
changes departments within the job or changes jobs within the department,
new rows get inserted into this table with old job information of the
employee. Contains a complex primary key: employee_id+start_date.
References with jobs, employees, and departments tables.';
COMMENT ON COLUMN demo_hr.job_history.employee_id
     IS 'A not null column in the complex primary key employee_id+start_date.
Foreign key to employee_id column of the employee table';
COMMENT ON COLUMN demo_hr.job_history.start_date
     IS 'A not null column in the complex primary key employee_id+start_date.
Must be less than the end_date of the job_history table. (enforced by
constraint jhist_date_interval)';
COMMENT ON COLUMN demo_hr.job_history.end_date
     IS 'Last day of the employee in this job role. A not null column. Must be
greater than the start_date of the job_history table.
(enforced by constraint jhist_date_interval)';
COMMENT ON COLUMN demo_hr.job_history.job_id
     IS 'Job role in which the employee worked in the past; foreign key to
job_id column in the jobs table. A not null column.';
COMMENT ON COLUMN demo_hr.job_history.department_id
     IS 'Department id in which the employee worked in the past; foreign key to deparment_id column in the departments table';

CREATE TABLE demo_hr.jobs(
    job_id CHARACTER VARYING(10) NOT NULL,
    job_title CHARACTER VARYING(35) NOT NULL,
    min_salary INTEGER,
    max_salary INTEGER
)
        WITH (
        OIDS=FALSE
        );
COMMENT ON TABLE demo_hr.jobs
     IS 'jobs table with job titles and salary ranges.
References with employees and job_history table.';
COMMENT ON COLUMN demo_hr.jobs.job_id
     IS 'Primary key of jobs table.';
COMMENT ON COLUMN demo_hr.jobs.job_title
     IS 'A not null column that shows job title, e.g. AD_VP, FI_ACCOUNTANT';
COMMENT ON COLUMN demo_hr.jobs.min_salary
     IS 'Minimum salary for a job title.';
COMMENT ON COLUMN demo_hr.jobs.max_salary
     IS 'Maximum salary for a job title';

CREATE TABLE demo_hr.locations(
    location_id INTEGER NOT NULL,
    street_address CHARACTER VARYING(40),
    postal_code CHARACTER VARYING(12),
    city CHARACTER VARYING(30) NOT NULL,
    state_province CHARACTER VARYING(25),
    country_id CHARACTER(2)
)
        WITH (
        OIDS=FALSE
        );
COMMENT ON TABLE demo_hr.locations
     IS 'Locations table that contains specific address of a specific office,
warehouse, and/or production site of a company. Does not store addresses /
locations of customers. references with the departments and countries tables. ';
COMMENT ON COLUMN demo_hr.locations.location_id
     IS 'Primary key of locations table';
COMMENT ON COLUMN demo_hr.locations.street_address
     IS 'Street address of an office, warehouse, or production site of a company.
Contains building number and street name';
COMMENT ON COLUMN demo_hr.locations.postal_code
     IS 'Postal code of the location of an office, warehouse, or production site
of a company. ';
COMMENT ON COLUMN demo_hr.locations.city
     IS 'A not null column that shows city where an office, warehouse, or
production site of a company is located. ';
COMMENT ON COLUMN demo_hr.locations.state_province
     IS 'State or Province where an office, warehouse, or production site of a
company is located.';
COMMENT ON COLUMN demo_hr.locations.country_id
     IS 'Country where an office, warehouse, or production site of a company is
located. Foreign key to country_id column of the countries table.';

CREATE TABLE demo_hr.price_history(
    price_id NUMERIC NOT NULL,
    product_id NUMERIC,
    old_price DOUBLE PRECISION,
    new_price DOUBLE PRECISION,
    update_date TIMESTAMP(0) WITHOUT TIME ZONE
)
        WITH (
        OIDS=FALSE
        );

CREATE TABLE demo_hr.regions(
    region_id NUMERIC NOT NULL,
    region_name CHARACTER VARYING(25)
)
        WITH (
        OIDS=FALSE
        );
COMMENT ON TABLE demo_hr.regions
     IS 'Regions table that contains region numbers and names. references with the Countries table.';
COMMENT ON COLUMN demo_hr.regions.region_id
     IS 'Primary key of regions table.';
COMMENT ON COLUMN demo_hr.regions.region_name
     IS 'Names of regions. Locations are in the countries of these regions.';

CREATE TABLE demo_hr.review_history(
    review_id NUMERIC NOT NULL,
    employee_id NUMERIC,
    review_date TIMESTAMP(0) WITHOUT TIME ZONE,
    performance_score DOUBLE PRECISION,
    old_salary DOUBLE PRECISION,
    new_salary DOUBLE PRECISION,
    percent_increase DOUBLE PRECISION
)
        WITH (
        OIDS=FALSE
        );

CREATE TABLE demo_hr.salary_history(
    history_id NUMERIC NOT NULL,
    employee_id NUMERIC NOT NULL,
    old_salary DOUBLE PRECISION,
    new_salary DOUBLE PRECISION,
    effective_date TIMESTAMP(0) WITHOUT TIME ZONE,
    created_date TIMESTAMP(0) WITHOUT TIME ZONE
)
        WITH (
        OIDS=FALSE
        );

-- ------------ Write CREATE-VIEW-stage scripts -----------

CREATE OR REPLACE  VIEW demo_hr.emp_details_view (employee_id, job_id, manager_id, department_id, location_id, country_id, first_name, last_name, salary, commission_pct, department_name, job_title, city, state_province, country_name, region_name) AS
SELECT
    e.employee_id, e.job_id, e.manager_id, e.department_id, d.location_id, l.country_id, e.first_name, e.last_name, e.salary, e.commission_pct, d.department_name, j.job_title, l.city, l.state_province, c.country_name, r.region_name
    FROM demo_hr.employees AS e, demo_hr.departments AS d, demo_hr.jobs AS j, demo_hr.locations AS l, demo_hr.countries AS c, demo_hr.regions AS r
    WHERE e.department_id = d.department_id AND d.location_id = l.location_id AND l.country_id = c.country_id AND c.region_id = r.region_id AND j.job_id = e.job_id;

-- ------------ Write CREATE-INDEX-stage scripts -----------

CREATE INDEX dept_location_ix
ON demo_hr.departments
USING BTREE (location_id ASC);

CREATE INDEX emp_department_ix
ON demo_hr.employees
USING BTREE (department_id ASC);

CREATE INDEX emp_job_ix
ON demo_hr.employees
USING BTREE (job_id ASC);

CREATE INDEX emp_manager_ix
ON demo_hr.employees
USING BTREE (manager_id ASC);

CREATE INDEX emp_name_ix
ON demo_hr.employees
USING BTREE (last_name ASC, first_name ASC);

CREATE INDEX jhist_department_ix
ON demo_hr.job_history
USING BTREE (department_id ASC);

CREATE INDEX jhist_employee_ix
ON demo_hr.job_history
USING BTREE (employee_id ASC);

CREATE INDEX jhist_job_ix
ON demo_hr.job_history
USING BTREE (job_id ASC);

CREATE INDEX loc_city_ix
ON demo_hr.locations
USING BTREE (city ASC);

CREATE INDEX loc_country_ix
ON demo_hr.locations
USING BTREE (country_id ASC);

CREATE INDEX loc_state_province_ix
ON demo_hr.locations
USING BTREE (state_province ASC);

-- ------------ Write CREATE-CONSTRAINT-stage scripts -----------

ALTER TABLE demo_hr.audit_log
ADD PRIMARY KEY (log_id);

ALTER TABLE demo_hr.countries
ADD CONSTRAINT country_c_id_pk PRIMARY KEY (country_id);

ALTER TABLE demo_hr.departments
ADD CONSTRAINT dept_id_pk PRIMARY KEY (department_id);

ALTER TABLE demo_hr.employees
ADD CONSTRAINT emp_email_uk UNIQUE (email);

ALTER TABLE demo_hr.employees
ADD CONSTRAINT emp_emp_id_pk PRIMARY KEY (employee_id);

ALTER TABLE demo_hr.employees
ADD CONSTRAINT emp_salary_min CHECK (salary > 0);

ALTER TABLE demo_hr.inventory
ADD PRIMARY KEY (product_id);

ALTER TABLE demo_hr.inventory_audit
ADD PRIMARY KEY (audit_id);

ALTER TABLE demo_hr.job_history
ADD CONSTRAINT jhist_date_interval CHECK (end_date > start_date);

ALTER TABLE demo_hr.job_history
ADD CONSTRAINT jhist_emp_id_st_date_pk PRIMARY KEY (employee_id, start_date);

ALTER TABLE demo_hr.jobs
ADD CONSTRAINT job_id_pk PRIMARY KEY (job_id);

ALTER TABLE demo_hr.locations
ADD CONSTRAINT loc_id_pk PRIMARY KEY (location_id);

ALTER TABLE demo_hr.price_history
ADD PRIMARY KEY (price_id);

ALTER TABLE demo_hr.regions
ADD CONSTRAINT reg_id_pk PRIMARY KEY (region_id);

ALTER TABLE demo_hr.review_history
ADD PRIMARY KEY (review_id);

ALTER TABLE demo_hr.salary_history
ADD PRIMARY KEY (history_id);

-- ------------ Write CREATE-FOREIGN-KEY-CONSTRAINT-stage scripts -----------

ALTER TABLE demo_hr.countries
ADD CONSTRAINT countr_reg_fk FOREIGN KEY (region_id) 
REFERENCES demo_hr.regions (region_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.departments
ADD CONSTRAINT dept_loc_fk FOREIGN KEY (location_id) 
REFERENCES demo_hr.locations (location_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.departments
ADD CONSTRAINT dept_mgr_fk FOREIGN KEY (manager_id) 
REFERENCES demo_hr.employees (employee_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.employees
ADD CONSTRAINT emp_dept_fk FOREIGN KEY (department_id) 
REFERENCES demo_hr.departments (department_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.employees
ADD CONSTRAINT emp_job_fk FOREIGN KEY (job_id) 
REFERENCES demo_hr.jobs (job_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.employees
ADD CONSTRAINT emp_manager_fk FOREIGN KEY (manager_id) 
REFERENCES demo_hr.employees (employee_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.job_history
ADD CONSTRAINT jhist_dept_fk FOREIGN KEY (department_id) 
REFERENCES demo_hr.departments (department_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.job_history
ADD CONSTRAINT jhist_emp_fk FOREIGN KEY (employee_id) 
REFERENCES demo_hr.employees (employee_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.job_history
ADD CONSTRAINT jhist_job_fk FOREIGN KEY (job_id) 
REFERENCES demo_hr.jobs (job_id)
ON DELETE NO ACTION;

ALTER TABLE demo_hr.locations
ADD CONSTRAINT loc_c_id_fk FOREIGN KEY (country_id) 
REFERENCES demo_hr.countries (country_id)
ON DELETE NO ACTION;

-- ------------ Write CREATE-FUNCTION-stage scripts -----------

CREATE OR REPLACE FUNCTION demo_hr.audit_log_pkg$extract_table_name(IN p_full_name TEXT)
RETURNS TEXT
AS
$BODY$
DECLARE
    v_pos DOUBLE PRECISION;
    v_result CHARACTER VARYING(100);
BEGIN
/* Use INSTR to find the position of '.' */
    v_pos := aws_oracle_ext.INSTR(p_full_name, '.', - 1);

    IF v_pos > 0 THEN
        v_result := aws_oracle_ext.substr(p_full_name, v_pos + 1);
    ELSE
        v_result := p_full_name;
    END IF;
    RETURN v_result;
    EXCEPTION
        WHEN others THEN
            RETURN NULL;
END;
$BODY$
LANGUAGE  plpgsql;

CREATE OR REPLACE FUNCTION demo_hr.audit_log_pkg$get_user_actions(IN p_user TEXT, IN p_days DOUBLE PRECISION)
RETURNS REFCURSOR
AS
$BODY$
DECLARE
    v_cursor REFCURSOR;
    v_cursor$ATTRIBUTES aws_oracle_data.TCursorAttributes := ROW (FALSE, NULL, NULL, NULL);
BEGIN
    v_cursor := NULL;
    OPEN v_cursor FOR
    SELECT
        log_id, table_name, action, action_date, record_id
        FROM demo_hr.audit_log
        WHERE user_name = p_user AND action_date >= (SELECT
            (CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0)) - (p_days::NUMERIC || ' days')::INTERVAL
        ORDER BY action_date DESC;
    v_cursor$ATTRIBUTES := ROW (TRUE, 0, NULL, NULL);
    RETURN v_cursor;
END;
$BODY$
LANGUAGE  plpgsql;

CREATE OR REPLACE FUNCTION demo_hr.hr_analytics_pkg$get_department_stats(IN p_department_id DOUBLE PRECISION)
RETURNS REFCURSOR
AS
$BODY$
DECLARE
    v_cursor REFCURSOR;
    v_cursor$ATTRIBUTES aws_oracle_data.TCursorAttributes := ROW (FALSE, NULL, NULL, NULL);
BEGIN
    v_cursor := NULL;
    OPEN v_cursor FOR
    SELECT
        d.department_name, COUNT(e.employee_id) AS employee_count, AVG(e.salary) AS avg_salary, MIN(e.salary) AS min_salary, MAX(e.salary) AS max_salary, SUM(e.salary) AS total_salary
        FROM demo_hr.departments AS d
        LEFT OUTER JOIN demo_hr.employees AS e
            ON d.department_id = e.department_id
        WHERE d.department_id = p_department_id
        GROUP BY d.department_name;
    v_cursor$ATTRIBUTES := ROW (TRUE, 0, NULL, NULL);
    RETURN v_cursor;
    EXCEPTION
        WHEN no_data_found THEN
            RETURN NULL;
        WHEN others THEN
            RAISE USING hint = -20030, message = CONCAT_WS('', 'Stats failed: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE  plpgsql;

CREATE OR REPLACE FUNCTION demo_hr.hr_analytics_pkg$get_grade_description(IN p_grade TEXT)
RETURNS TEXT
AS
$BODY$
DECLARE
    v_result CHARACTER VARYING(50);
BEGIN
/* Use CASE instead of DECODE (works in PL/SQL) */
    v_result :=
    CASE p_grade
        WHEN 'A' THEN 'Excellent'
        WHEN 'B' THEN 'Good'
        WHEN 'C' THEN 'Average'
        WHEN 'D' THEN 'Below Average'
        WHEN 'F' THEN 'Fail'
        ELSE 'Unknown'
    END;
    RETURN v_result;
    EXCEPTION
        WHEN others THEN
            RETURN 'Unknown';
END;
$BODY$
LANGUAGE  plpgsql;

CREATE OR REPLACE FUNCTION demo_hr.hr_compensation_pkg$calculate_bonus(IN p_emp_id TEXT, IN p_bonus_percent DOUBLE PRECISION)
RETURNS DOUBLE PRECISION
AS
$BODY$
DECLARE
    v_salary DOUBLE PRECISION;
    v_bonus DOUBLE PRECISION;
    v_count DOUBLE PRECISION;
BEGIN
/* Check if employee exists */
    SELECT
        COUNT(*)
        INTO STRICT v_count
        FROM demo_hr.employees
        WHERE employee_id = (SELECT
            aws_oracle_ext.TO_NUMBER(p_emp_id));

    IF v_count = 0 THEN
        RAISE USING hint = -20001, message = CONCAT_WS('', 'Employee not found with ID: ', p_emp_id), detail = 'User-defined exception';
    END IF;
    /* Get salary */
    SELECT
        salary
        INTO STRICT v_salary
        FROM demo_hr.employees
        WHERE employee_id = (SELECT
            aws_oracle_ext.TO_NUMBER(p_emp_id));
    /* Calculate bonus */
    v_bonus := v_salary * (p_bonus_percent / 100::NUMERIC);
    RETURN v_bonus;
    EXCEPTION
        WHEN no_data_found THEN
            RETURN 0;
        WHEN others THEN
            RAISE USING hint = -20002, message = CONCAT_WS('', 'Error calculating bonus: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE  plpgsql;

CREATE OR REPLACE FUNCTION demo_hr.hr_compensation_pkg$get_employee_compensation(IN p_emp_id DOUBLE PRECISION, OUT p_salary DOUBLE PRECISION, OUT p_bonus DOUBLE PRECISION, OUT f$result TEXT)
AS
$BODY$
DECLARE
    v_emp_name CHARACTER VARYING(100);
BEGIN
    SELECT
        CONCAT_WS('', first_name, ' ', last_name), salary, salary * 0.10
        INTO STRICT v_emp_name, p_salary, p_bonus
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;
    f$result := v_emp_name;
    RETURN;
    EXCEPTION
        WHEN no_data_found THEN
            p_salary := 0;
            p_bonus := 0;
            f$result := 'Employee not found';
            RETURN;
END;
$BODY$
LANGUAGE  plpgsql;

CREATE OR REPLACE FUNCTION demo_hr.inventory_pkg$get_low_stock_products(IN p_threshold DOUBLE PRECISION)
RETURNS REFCURSOR
AS
$BODY$
DECLARE
    v_cursor REFCURSOR;
    v_cursor$ATTRIBUTES aws_oracle_data.TCursorAttributes := ROW (FALSE, NULL, NULL, NULL);
BEGIN
/* BULK COLLECT example (using cursor) */
    v_cursor := NULL;
    OPEN v_cursor FOR
    SELECT
        product_id, product_name, quantity, reorder_level
        FROM demo_hr.inventory
        WHERE quantity < p_threshold
        ORDER BY quantity ASC;
    v_cursor$ATTRIBUTES := ROW (TRUE, 0, NULL, NULL);
    RETURN v_cursor;
    EXCEPTION
        WHEN others THEN
            RAISE USING hint = -20021, message = CONCAT_WS('', 'Failed to get low stock: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE  plpgsql;

CREATE OR REPLACE FUNCTION demo_hr.secure_employees$employees()
RETURNS trigger
AS
$BODY$
BEGIN
    BEGIN
    /*
    [5340 - Severity CRITICAL - PostgreSQL doesn't support the DEMO_HR.SECURE_DML() function. Revise your code to use another function or create a user-defined function.]
    secure_dml
    */
    END;

    IF TG_OP = 'INSERT' THEN
        RETURN NULL;
    ELSIF TG_OP = 'UPDATE' THEN
        RETURN NULL;
    ELSIF TG_OP = 'DELETE' THEN
        RETURN NULL;
    END IF;
END;
$BODY$
LANGUAGE  plpgsql;

CREATE OR REPLACE FUNCTION demo_hr.update_job_history$employees()
RETURNS trigger
AS
$BODY$
BEGIN
    BEGIN
    /*
    [5340 - Severity CRITICAL - PostgreSQL doesn't support the DEMO_HR.ADD_JOB_HISTORY(NUMBER,DATE,DATE,VARCHAR2,NUMBER) function. Revise your code to use another function or create a user-defined function.]
    add_job_history (:old.employee_id,
                         :old.hire_date,
                         SYSDATE,
                         :old.job_id,
                         :old.department_id)
    */
    END;
    RETURN NEW;
END;
$BODY$
LANGUAGE  plpgsql;

-- ------------ Write CREATE-PROCEDURE-stage scripts -----------

CREATE OR REPLACE PROCEDURE demo_hr.add_job_history(IN p_emp_id DOUBLE PRECISION, IN p_start_date TIMESTAMP WITHOUT TIME ZONE, IN p_end_date TIMESTAMP WITHOUT TIME ZONE, IN p_job_id TEXT, IN p_department_id DOUBLE PRECISION)
AS 
$BODY$
BEGIN
    INSERT INTO demo_hr.job_history (employee_id, start_date, end_date, job_id, department_id)
    VALUES (p_emp_id, p_start_date, p_end_date, p_job_id, p_department_id);
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.audit_log_pkg$log_action(IN p_table_name TEXT, IN p_action TEXT, IN p_user TEXT, IN p_record_id DOUBLE PRECISION)
AS 
$BODY$
DECLARE
    v_log_id DOUBLE PRECISION;
BEGIN
/* Use sequence */
    SELECT
        nextval('demo_hr.audit_log_seq')
        INTO STRICT v_log_id;
    INSERT INTO demo_hr.audit_log (log_id, table_name, action, user_name, record_id, action_date, ip_address)
    VALUES (v_log_id, p_table_name, p_action, COALESCE(p_user, SESSION_USER), p_record_id, aws_oracle_ext.systimestamp(), aws_oracle_ext.SYS_CONTEXT('USERENV', 'IP_ADDRESS'));
    /*
    [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
    COMMIT
    */
    EXCEPTION
        WHEN others THEN
            /*
            [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
            ROLLBACK
            */
            RAISE USING hint = -20010, message = CONCAT_WS('', 'Logging failed: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.audit_log_pkg$purge_old_logs(IN p_days DOUBLE PRECISION)
AS 
$BODY$
DECLARE
    v_count DOUBLE PRECISION;
BEGIN
/* Dynamic SQL with EXECUTE IMMEDIATE */
    EXECUTE 'DELETE FROM demo_hr.audit_log WHERE action_date < (SELECT (CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING(''aws_oracle_ext.tz'', TRUE), ''UTC''))::TIMESTAMP(0)) - (1::NUMERIC || '' days'')::INTERVAL' USING p_days;
    GET DIAGNOSTICS v_count = ROW_COUNT;
    /* Log the purge action */
    PERFORM log_action('AUDIT_LOG', 'PURGE', 'SYSTEM', v_count);
    /*
    [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
    COMMIT
    */
    EXCEPTION
        WHEN others THEN
            /*
            [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
            ROLLBACK
            */
            RAISE USING hint = -20011, message = CONCAT_WS('', 'Purge failed: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.hr_analytics_pkg$export_table_data(IN p_table_name TEXT, IN p_file_name TEXT)
AS 
$BODY$
DECLARE
    v_sql CHARACTER VARYING(1000);
    v_count DOUBLE PRECISION;
BEGIN
/* Check table exists (EXECUTE IMMEDIATE with SELECT) */
    EXECUTE CONCAT_WS('', 'SELECT COUNT(*) FROM  ', p_table_name) INTO STRICT v_count;

    IF v_count = 0 THEN
        RAISE USING hint = -20031, message = CONCAT_WS('', 'Table ', p_table_name, ' is empty'), detail = 'User-defined exception';
    END IF;
    /* Dynamic SQL for export (UTL_FILE not in PostgreSQL) */
    v_sql := CONCAT_WS('', 'SELECT * FROM ', p_table_name);
    /* Log the export */
    PERFORM log_action(p_table_name, 'EXPORT', SESSION_USER, v_count);
    /* Dynamic cursor */
    EXECUTE v_sql;
    EXCEPTION
        WHEN others THEN
            RAISE USING hint = -20032, message = CONCAT_WS('', 'Export failed: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.hr_analytics_pkg$get_employee_summary(IN p_emp_id DOUBLE PRECISION, OUT p_name TEXT, OUT p_dept TEXT, OUT p_salary DOUBLE PRECISION, OUT p_bonus DOUBLE PRECISION)
AS 
$BODY$
BEGIN
    SELECT
        CONCAT_WS('', e.first_name, ' ', e.last_name), d.department_name, e.salary, e.salary * 0.15
        INTO STRICT p_name, p_dept, p_salary, p_bonus
        FROM demo_hr.employees AS e
        JOIN demo_hr.departments AS d
            ON e.department_id = d.department_id
        WHERE e.employee_id = p_emp_id;
    EXCEPTION
        WHEN no_data_found THEN
            p_name := NULL;
            p_dept := NULL;
            p_salary := 0;
            p_bonus := 0;
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.hr_compensation_pkg$apply_annual_review(IN p_emp_id DOUBLE PRECISION, IN p_performance_score DOUBLE PRECISION)
AS 
$BODY$
DECLARE
    v_current_salary DOUBLE PRECISION;
    v_new_salary DOUBLE PRECISION;
    v_percent_increase DOUBLE PRECISION;
    v_emp_status CHARACTER VARYING(20);
BEGIN
/* Get current salary */
    SELECT
        salary, status
        INTO STRICT v_current_salary, v_emp_status
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;
    /* Dynamic calculation based on score */

    IF p_performance_score >= 5 THEN
        v_percent_increase := 10;
    ELSIF p_performance_score >= 4 THEN
        v_percent_increase := 5;
    ELSIF p_performance_score >= 3 THEN
        v_percent_increase := 2;
    ELSE
        v_percent_increase := 0;
    END IF;
    v_new_salary := v_current_salary * (1 + v_percent_increase / 100::NUMERIC);
    /* Update salary */
    UPDATE demo_hr.employees
    SET salary = v_new_salary
        WHERE employee_id = p_emp_id;
    /* Use SYSDATE (timezone-sensitive) */
    INSERT INTO demo_hr.review_history (employee_id, review_date, performance_score, old_salary, new_salary, percent_increase)
    VALUES (p_emp_id, (CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0), p_performance_score, v_current_salary, v_new_salary, v_percent_increase);
    /*
    [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
    COMMIT
    */
    EXCEPTION
        WHEN no_data_found THEN
            RAISE USING hint = -20005, message = 'Employee not found', detail = 'User-defined exception';
        WHEN others THEN
            /*
            [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
            ROLLBACK
            */
            RAISE USING hint = -20006, message = CONCAT_WS('', 'Review failed: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.hr_compensation_pkg$update_compensation(IN p_emp_id DOUBLE PRECISION, IN p_effective_date TIMESTAMP WITHOUT TIME ZONE, IN p_new_salary DOUBLE PRECISION)
AS 
$BODY$
DECLARE
    v_old_salary DOUBLE PRECISION;
    v_count DOUBLE PRECISION;
BEGIN
/* Check employee exists */
    SELECT
        COUNT(*)
        INTO STRICT v_count
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;

    IF v_count = 0 THEN
        RAISE USING hint = -20003, message = CONCAT_WS('', 'Employee ', p_emp_id, ' not found'), detail = 'User-defined exception';
    END IF;
    /* Get old salary */
    SELECT
        salary
        INTO STRICT v_old_salary
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;
    /* Update salary */
    UPDATE demo_hr.employees
    SET salary = p_new_salary
        WHERE employee_id = p_emp_id;
    /* Log the change (using DATE with time) */
    INSERT INTO demo_hr.salary_history (employee_id, old_salary, new_salary, effective_date, created_date)
    VALUES (p_emp_id, v_old_salary, p_new_salary, p_effective_date, (CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0));
    /*
    [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
    COMMIT
    */
    EXCEPTION
        WHEN others THEN
            /*
            [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
            ROLLBACK
            */
            RAISE USING hint = -20004, message = CONCAT_WS('', 'Update failed: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.inventory_pkg$batch_update_prices(IN p_percent_increase DOUBLE PRECISION)
AS 
$BODY$
DECLARE
    aws_oracle_ext$array_id$temporary BIGINT;
    v_products VARCHAR(100) := 'v_products';
    vDataSet JSON[];
BEGIN
/* BULK COLLECT into array */
    aws_oracle_ext$array_id$temporary := aws_oracle_ext.array$create_array(p_array_name => 'v_products', p_procedure_name => 'demo_hr.inventory_pkg$batch_update_prices');
    PERFORM aws_oracle_ext.array$add_fields_to_array(p_array_id => aws_oracle_ext$array_id$temporary, p_fields => '[{"":"DOUBLE PRECISION"}]');
    PERFORM aws_oracle_ext.array$create_storage_table(p_array_name => 'v_products', p_procedure_name => 'demo_hr.inventory_pkg$batch_update_prices', p_cast_type_name => 'demo_hr.inventory_pkg$product_list$90ad9037$c', pWithData => FALSE);
    PERFORM aws_oracle_ext.array$create_storage_table(p_array_name => 'v_products', p_procedure_name => 'demo_hr.inventory_pkg$batch_update_prices', p_cast_type_name => 'demo_hr.inventory_pkg$product_list$90ad9037$c', pWithData => FALSE);
    SELECT
        ARRAY_AGG(ROW_TO_JSON(ROW (blk.*)::demo_hr.inventory_pkg$product_list$90ad9037$c))
        INTO vDataSet
        FROM (SELECT
            product_id AS product_id
            FROM demo_hr.inventory
            WHERE last_updated < (SELECT
                (CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0)) - (90::NUMERIC || ' days')::INTERVAL) AS blk
        WHERE last_updated < (SELECT
            (CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0)) - (90::NUMERIC || ' days')::INTERVAL;
    PERFORM aws_oracle_ext.bulk$collect_statement_to_assoc(pInto => ARRAY['v_products'], pProcedureName => 'demo_hr.inventory_pkg$batch_update_prices', pDataSet => vDataSet);
    /* FORALL bulk DML */
    UPDATE demo_hr.inventory AS e
    SET price = price * (1 + p_percent_increase / 100::NUMERIC), price_updated = (CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0)
    FROM (SELECT
        (v_products_coll).column_value
        FROM ROWS FROM (aws_oracle_ext.table(pVal => '{"Array Name": "v_products", "Procedure Name": "demo_hr.inventory_pkg$batch_update_prices"}'::JSONB, pValType => 'ASSOC', pTypeToCast => 'demo_hr.inventory_pkg$product_list$90ad9037$c', pIndexes => ARRAY(SELECT
            aws_bounds
            FROM GENERATE_SERIES(ROUND(1)::BIGINT, ROUND(aws_oracle_ext.array$count('v_products', 'demo_hr.inventory_pkg$batch_update_prices'))::BIGINT)
                AS aws_bounds (aws_bounds))) AS (v_products_coll demo_hr.inventory_pkg$product_list$90ad9037$c))) AS src
        WHERE e.product_id = src.column_value;
    /* Log how many were updated */
    
    /*
    [9996 - Severity CRITICAL - Transformer error occurred in plSqlStatement. Please submit report to developers.]
    FORALL i IN 1 .. v_products.COUNT
                INSERT INTO price_history (product_id,
                                           old_price,
                                           new_price,
                                           update_date)
                    SELECT product_id,
                           price,
                           price * (1 + p_percent_increase / 100),
                           SYSDATE
                      FROM inventory
                     WHERE product_id = v_products (i)
    */
    
    /*
    [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
    COMMIT
    */
    PERFORM aws_oracle_ext.array$clear_procedure('demo_hr.inventory_pkg$batch_update_prices');
    EXCEPTION
        WHEN others THEN
            /*
            [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
            ROLLBACK
            */
            RAISE USING hint = -20022, message = CONCAT_WS('', 'Batch update failed: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.inventory_pkg$log_inventory_change()
AS 
$BODY$
DECLARE
    aws_params JSON := json_build_object('p_product_id', p_product_id, 'p_old_qty', p_old_qty, 'p_new_qty', p_new_qty);
    aws_session_env JSON;
BEGIN
    SELECT
        *
        FROM aws_oracle_ext.autonomous_exec('CALL demo_hr.inventory_pkg$log_inventory_change$at('||quote_nullable(aws_params)||','||quote_nullable(aws_session_env)||')')
        INTO aws_params, aws_session_env;
END
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.inventory_pkg$log_inventory_change()
AS 
$BODY$
DECLARE
    aws_params JSON := json_build_object('p_product_id', p_product_id, 'p_old_qty', p_old_qty, 'p_new_qty', p_new_qty);
    aws_session_env JSON;
BEGIN
    SELECT
        *
        FROM aws_oracle_ext.autonomous_exec('CALL demo_hr.inventory_pkg$log_inventory_change$at('||quote_nullable(aws_params)||','||quote_nullable(aws_session_env)||')')
        INTO aws_params, aws_session_env;
END
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.inventory_pkg$log_inventory_change$at(INOUT aws_params JSON, INOUT aws_session_env JSON)
AS 
$BODY$
DECLARE
    p_product_id DOUBLE PRECISION;
    p_old_qty DOUBLE PRECISION;
    p_new_qty DOUBLE PRECISION;
BEGIN
    SELECT
        t.p_product_id, t.p_old_qty, t.p_new_qty
        INTO p_product_id, p_old_qty, p_new_qty
        FROM json_to_record(aws_params)
            AS t (p_product_id DOUBLE PRECISION, p_old_qty DOUBLE PRECISION, p_new_qty DOUBLE PRECISION);
    INSERT INTO demo_hr.inventory_audit (audit_id, product_id, old_quantity, new_quantity, change_date)
    VALUES (nextval('demo_hr.inventory_audit_seq'), p_product_id, p_old_qty, p_new_qty, (CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0));
    /*
    [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
    COMMIT
    */
/*
[5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
WHEN OTHERS
        THEN
            ROLLBACK;
*/
/*
[5580 - Severity CRITICAL - The exception block in the converted code is empty. Review the converted code and convert your source code manually where necessary.]
EXCEPTION
       WHEN OTHERS
       THEN
           ROLLBACK;
*/
END;
$BODY$
LANGUAGE plpgsql;
COMMENT ON PROCEDURE demo_hr.inventory_pkg$log_inventory_change$at(INOUT aws_params JSON, INOUT aws_session_env JSON)
     IS 'Belongs to: demo_hr.inventory_pkg$log_inventory_change';

CREATE OR REPLACE PROCEDURE demo_hr.inventory_pkg$upsert_inventory(IN p_product_id DOUBLE PRECISION, IN p_quantity DOUBLE PRECISION, IN p_location TEXT)
AS 
$BODY$
BEGIN
/* MERGE statement (SCT will flag this) */
    BEGIN
    /*
    [5340 - Severity CRITICAL - PostgreSQL doesn't support the {SUBQUERY}.PRODUCT_ID function. Revise your code to use another function or create a user-defined function.]
    MERGE INTO inventory t
                 USING (SELECT p_product_id AS product_id FROM DUAL) s
                    ON (t.product_id = s.product_id AND t.location = p_location)
            WHEN MATCHED
            THEN
                UPDATE SET quantity = p_quantity, last_updated = SYSDATE
            WHEN NOT MATCHED
            THEN
                INSERT     (product_id,
                            quantity,
                            location,
                            created_date,
                            last_updated)
                    VALUES (p_product_id,
                            p_quantity,
                            p_location,
                            SYSDATE,
                            SYSDATE)
    */
    /*
    [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
    COMMIT
    */
    END;
    EXCEPTION
        WHEN others THEN
            /*
            [5035 - Severity CRITICAL - Your code ends a transaction inside a block with exception handlers. Revise your code to move transaction control to the application side and try again.]
            ROLLBACK
            */
            RAISE USING hint = -20020, message = CONCAT_WS('', 'Upsert failed: ', SQLERRM), detail = 'User-defined exception';
END;
$BODY$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE demo_hr.secure_dml()
AS 
$BODY$
BEGIN
    IF aws_oracle_ext.TO_CHAR((CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0), 'HH24:MI') NOT BETWEEN '08:00' AND '18:00' OR aws_oracle_ext.TO_CHAR((CLOCK_TIMESTAMP() AT TIME ZONE COALESCE(CURRENT_SETTING('aws_oracle_ext.tz', TRUE), 'UTC'))::TIMESTAMP(0), 'DY') IN ('SAT', 'SUN') THEN
        RAISE USING hint = -20205, message = 'You may only make changes during normal office hours', detail = 'User-defined exception';
    END IF;
END;
$BODY$
LANGUAGE plpgsql;

-- ------------ Write CREATE-TRIGGER-stage scripts -----------

CREATE TRIGGER secure_employees
BEFORE INSERT OR UPDATE OR DELETE
ON demo_hr.employees
FOR EACH STATEMENT
EXECUTE PROCEDURE demo_hr.secure_employees$employees();

CREATE TRIGGER update_job_history
AFTER UPDATE OF JOB_ID, DEPARTMENT_ID
ON demo_hr.employees
FOR EACH ROW
EXECUTE PROCEDURE demo_hr.update_job_history$employees();

