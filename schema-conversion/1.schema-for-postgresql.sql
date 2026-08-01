create schema if not exists demo_hr;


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

-- ------------ Write DROP-SEQUENCE-stage scripts -----------

DROP SEQUENCE IF EXISTS demo_hr.audit_log_seq;

DROP SEQUENCE IF EXISTS demo_hr.departments_seq;

DROP SEQUENCE IF EXISTS demo_hr.employees_seq;

DROP SEQUENCE IF EXISTS demo_hr.inventory_audit_seq;

DROP SEQUENCE IF EXISTS demo_hr.locations_seq;

DROP SEQUENCE IF EXISTS demo_hr.price_history_seq;

DROP SEQUENCE IF EXISTS demo_hr.review_history_seq;

DROP SEQUENCE IF EXISTS demo_hr.salary_history_seq;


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
