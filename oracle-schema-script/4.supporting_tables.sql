-- ============================================================
-- Complete Setup for demo_hr Schema
-- Run this before installing any packages
-- ============================================================

-- 1. Create Sequences
CREATE SEQUENCE demo_hr.audit_log_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE demo_hr.inventory_audit_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE demo_hr.price_history_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE demo_hr.salary_history_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE demo_hr.review_history_seq START WITH 1 INCREMENT BY 1;

-- 2. Create Salary History Table
CREATE TABLE demo_hr.salary_history (
    history_id NUMBER PRIMARY KEY,
    employee_id NUMBER NOT NULL,
    old_salary NUMBER(10,2),
    new_salary NUMBER(10,2),
    effective_date DATE,
    created_date DATE
);

-- 3. Create Review History Table
CREATE TABLE demo_hr.review_history (
    review_id NUMBER PRIMARY KEY,
    employee_id NUMBER,
    review_date DATE,
    performance_score NUMBER(2,1),
    old_salary NUMBER(10,2),
    new_salary NUMBER(10,2),
    percent_increase NUMBER(5,2)
);

-- 4. Create Audit Log Table
CREATE TABLE demo_hr.audit_log (
    log_id NUMBER PRIMARY KEY,
    table_name VARCHAR2(100),
    action VARCHAR2(20),
    user_name VARCHAR2(100),
    record_id NUMBER,
    action_date TIMESTAMP,
    ip_address VARCHAR2(50)
);

-- 5. Create Inventory Table (if not already exists)
CREATE TABLE demo_hr.inventory (
    product_id NUMBER PRIMARY KEY,
    product_name VARCHAR2(100),
    quantity NUMBER,
    price NUMBER(10,2),
    location VARCHAR2(50),
    reorder_level NUMBER,
    last_updated DATE,
    created_date DATE,
    price_updated DATE
);

-- 6. Create Inventory Audit Table
CREATE TABLE demo_hr.inventory_audit (
    audit_id NUMBER PRIMARY KEY,
    product_id NUMBER,
    old_quantity NUMBER,
    new_quantity NUMBER,
    change_date DATE
);

-- 7. Create Price History Table
CREATE TABLE demo_hr.price_history (
    price_id NUMBER PRIMARY KEY,
    product_id NUMBER,
    old_price NUMBER(10,2),
    new_price NUMBER(10,2),
    update_date DATE
);

-- 8. Add Status Column to Employees (for compensation package)
ALTER TABLE demo_hr.employees ADD status VARCHAR2(20) DEFAULT 'ACTIVE';

-- 9. Insert Sample Inventory Data
INSERT INTO demo_hr.inventory (product_id, product_name, quantity, price, location, reorder_level, last_updated, created_date)
VALUES (1, 'Laptop Pro', 50, 1200.00, 'Warehouse A', 10, SYSDATE, SYSDATE);

INSERT INTO demo_hr.inventory (product_id, product_name, quantity, price, location, reorder_level, last_updated, created_date)
VALUES (2, 'Wireless Mouse', 200, 25.99, 'Warehouse B', 50, SYSDATE, SYSDATE);

INSERT INTO demo_hr.inventory (product_id, product_name, quantity, price, location, reorder_level, last_updated, created_date)
VALUES (3, 'USB-C Cable', 500, 12.50, 'Warehouse A', 100, SYSDATE, SYSDATE);

INSERT INTO demo_hr.inventory (product_id, product_name, quantity, price, location, reorder_level, last_updated, created_date)
VALUES (4, 'Monitor 27"', 30, 350.00, 'Warehouse C', 5, SYSDATE, SYSDATE);

INSERT INTO demo_hr.inventory (product_id, product_name, quantity, price, location, reorder_level, last_updated, created_date)
VALUES (5, 'Keyboard Mechanical', 75, 89.99, 'Warehouse B', 20, SYSDATE, SYSDATE);

-- 10. Insert Sample Salary History Data (from existing employees)
INSERT INTO demo_hr.salary_history (history_id, employee_id, old_salary, new_salary, effective_date, created_date)
SELECT 
    salary_history_seq.NEXTVAL,
    employee_id,
    salary - 5000,
    salary,
    TRUNC(SYSDATE - 365),
    SYSDATE
FROM employees
WHERE ROWNUM <= 5;

-- 11. Insert Sample Audit Log Data
INSERT INTO demo_hr.audit_log (log_id, table_name, action, user_name, record_id, action_date, ip_address)
VALUES (audit_log_seq.NEXTVAL, 'EMPLOYEES', 'UPDATE', 'HR_USER', 100, SYSTIMESTAMP, '192.168.1.100');

INSERT INTO demo_hr.audit_log (log_id, table_name, action, user_name, record_id, action_date, ip_address)
VALUES (audit_log_seq.NEXTVAL, 'DEPARTMENTS', 'INSERT', 'ADMIN', 50, SYSTIMESTAMP, '192.168.1.101');

INSERT INTO demo_hr.audit_log (log_id, table_name, action, user_name, record_id, action_date, ip_address)
VALUES (audit_log_seq.NEXTVAL, 'EMPLOYEES', 'DELETE', 'HR_USER', 150, SYSTIMESTAMP, '192.168.1.100');

-- 12. Commit all changes
COMMIT;

-- 13. Verify everything exists
SELECT 'Salary History: ' || COUNT(*) AS Status FROM salary_history
UNION ALL
SELECT 'Review History: ' || COUNT(*) FROM review_history
UNION ALL
SELECT 'Audit Log: ' || COUNT(*) FROM audit_log
UNION ALL
SELECT 'Inventory: ' || COUNT(*) FROM inventory
UNION ALL
SELECT 'Inventory Audit: ' || COUNT(*) FROM inventory_audit
UNION ALL
SELECT 'Price History: ' || COUNT(*) FROM price_history;