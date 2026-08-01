CREATE OR REPLACE PACKAGE audit_log_pkg
AS
    -- Procedure with VARCHAR2 parameters
    PROCEDURE log_action (p_table_name   IN VARCHAR2,
                          p_action       IN VARCHAR2,
                          p_user         IN VARCHAR2,
                          p_record_id    IN NUMBER);

    -- Function with SYS_REFCURSOR (tricky for SCT)
    FUNCTION get_user_actions (p_user IN VARCHAR2, p_days IN NUMBER)
        RETURN SYS_REFCURSOR;

    -- Procedure with dynamic SQL (EXECUTE IMMEDIATE)
    PROCEDURE purge_old_logs (p_days IN NUMBER);

    -- Function with INSTR
    FUNCTION extract_table_name (p_full_name IN VARCHAR2)
        RETURN VARCHAR2;
END audit_log_pkg;
/


CREATE OR REPLACE PACKAGE hr_analytics_pkg
AS
    -- Function with pipelined output (advanced)
    FUNCTION get_department_stats (p_department_id IN NUMBER)
        RETURN SYS_REFCURSOR;

    -- Procedure with multiple OUT parameters
    PROCEDURE get_employee_summary (p_emp_id   IN     NUMBER,
                                    p_name        OUT VARCHAR2,
                                    p_dept        OUT VARCHAR2,
                                    p_salary      OUT NUMBER,
                                    p_bonus       OUT NUMBER);

    -- Function with NVL and DECODE (Oracle-specific)
    FUNCTION get_grade_description (p_grade IN VARCHAR2)
        RETURN VARCHAR2;

    -- Procedure with dynamic table name
    PROCEDURE export_table_data (p_table_name   IN VARCHAR2,
                                 p_file_name    IN VARCHAR2);
END hr_analytics_pkg;
/


CREATE OR REPLACE PACKAGE hr_compensation_pkg
AS
    -- Function with VARCHAR2 and NUMBER parameters
    FUNCTION calculate_bonus (p_emp_id          IN VARCHAR2,
                              p_bonus_percent   IN NUMBER)
        RETURN NUMBER;

    -- Function with OUT parameter (triggers SCT action)
    FUNCTION get_employee_compensation (p_emp_id   IN     NUMBER,
                                        p_salary      OUT NUMBER,
                                        p_bonus       OUT NUMBER)
        RETURN VARCHAR2;

    -- Procedure with DATE handling
    PROCEDURE update_compensation (p_emp_id           IN NUMBER,
                                   p_effective_date   IN DATE,
                                   p_new_salary       IN NUMBER);

    -- Procedure with RAISE_APPLICATION_ERROR
    PROCEDURE apply_annual_review (p_emp_id              IN NUMBER,
                                   p_performance_score   IN NUMBER);
END hr_compensation_pkg;
/


CREATE OR REPLACE PACKAGE inventory_pkg
AS
    -- Procedure with MERGE statement (not supported in PostgreSQL)
    PROCEDURE upsert_inventory (p_product_id   IN NUMBER,
                                p_quantity     IN NUMBER,
                                p_location     IN VARCHAR2);

    -- Function with BULK COLLECT (performance optimization)
    FUNCTION get_low_stock_products (p_threshold IN NUMBER)
        RETURN SYS_REFCURSOR;

    -- Procedure with FORALL (bulk DML)
    PROCEDURE batch_update_prices (p_percent_increase IN NUMBER);

    -- Procedure with autonomous transaction
    PROCEDURE log_inventory_change (p_product_id   IN NUMBER,
                                    p_old_qty      IN NUMBER,
                                    p_new_qty      IN NUMBER);
END inventory_pkg;
/

CREATE OR REPLACE PACKAGE BODY audit_log_pkg
AS
    PROCEDURE log_action (p_table_name   IN VARCHAR2,
                          p_action       IN VARCHAR2,
                          p_user         IN VARCHAR2,
                          p_record_id    IN NUMBER)
    IS
        v_log_id   NUMBER;
    BEGIN
        -- Use sequence
        SELECT audit_log_seq.NEXTVAL INTO v_log_id FROM DUAL;

        INSERT INTO audit_log (log_id,
                               table_name,
                               action,
                               user_name,
                               record_id,
                               action_date,
                               ip_address)
             VALUES (v_log_id,
                     p_table_name,
                     p_action,
                     NVL (p_user, USER),
                     p_record_id,
                     SYSTIMESTAMP,
                     SYS_CONTEXT ('USERENV', 'IP_ADDRESS'));

        COMMIT;
    EXCEPTION
        WHEN OTHERS
        THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR (-20010, 'Logging failed: ' || SQLERRM);
    END log_action;

    FUNCTION get_user_actions (p_user IN VARCHAR2, p_days IN NUMBER)
        RETURN SYS_REFCURSOR
    IS
        v_cursor   SYS_REFCURSOR;
    BEGIN
        OPEN v_cursor FOR
              SELECT log_id,
                     table_name,
                     action,
                     action_date,
                     record_id
                FROM audit_log
               WHERE user_name = p_user AND action_date >= SYSDATE - p_days
            ORDER BY action_date DESC;

        RETURN v_cursor;
    END get_user_actions;

    PROCEDURE purge_old_logs (p_days IN NUMBER)
    IS
        v_count   NUMBER;
    BEGIN
        -- Dynamic SQL with EXECUTE IMMEDIATE
        EXECUTE IMMEDIATE 'DELETE FROM audit_log WHERE action_date < SYSDATE - :1'
            USING p_days;

        v_count := SQL%ROWCOUNT;

        -- Log the purge action
        log_action ('AUDIT_LOG',
                    'PURGE',
                    'SYSTEM',
                    v_count);

        COMMIT;
    EXCEPTION
        WHEN OTHERS
        THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR (-20011, 'Purge failed: ' || SQLERRM);
    END purge_old_logs;

    FUNCTION extract_table_name (p_full_name IN VARCHAR2)
        RETURN VARCHAR2
    IS
        v_pos      NUMBER;
        v_result   VARCHAR2 (100);
    BEGIN
        -- Use INSTR to find the position of '.'
        v_pos := INSTR (p_full_name, '.', -1);

        IF v_pos > 0
        THEN
            v_result := SUBSTR (p_full_name, v_pos + 1);
        ELSE
            v_result := p_full_name;
        END IF;

        RETURN v_result;
    EXCEPTION
        WHEN OTHERS
        THEN
            RETURN NULL;
    END extract_table_name;
END audit_log_pkg;
/


CREATE OR REPLACE PACKAGE BODY hr_analytics_pkg
AS
    FUNCTION get_department_stats (p_department_id IN NUMBER)
        RETURN SYS_REFCURSOR
    IS
        v_cursor   SYS_REFCURSOR;
    BEGIN
        OPEN v_cursor FOR
              SELECT d.department_name,
                     COUNT (e.employee_id)     AS employee_count,
                     AVG (e.salary)            AS avg_salary,
                     MIN (e.salary)            AS min_salary,
                     MAX (e.salary)            AS max_salary,
                     SUM (e.salary)            AS total_salary
                FROM departments d
                     LEFT JOIN employees e ON d.department_id = e.department_id
               WHERE d.department_id = p_department_id
            GROUP BY d.department_name;

        RETURN v_cursor;
    EXCEPTION
        WHEN NO_DATA_FOUND
        THEN
            RETURN NULL;
        WHEN OTHERS
        THEN
            RAISE_APPLICATION_ERROR (-20030, 'Stats failed: ' || SQLERRM);
    END get_department_stats;

    PROCEDURE get_employee_summary (p_emp_id   IN     NUMBER,
                                    p_name        OUT VARCHAR2,
                                    p_dept        OUT VARCHAR2,
                                    p_salary      OUT NUMBER,
                                    p_bonus       OUT NUMBER)
    IS
    BEGIN
        SELECT e.first_name || ' ' || e.last_name,
               d.department_name,
               e.salary,
               e.salary * 0.15
          INTO p_name,
               p_dept,
               p_salary,
               p_bonus
          FROM employees  e
               JOIN departments d ON e.department_id = d.department_id
         WHERE e.employee_id = p_emp_id;
    EXCEPTION
        WHEN NO_DATA_FOUND
        THEN
            p_name := NULL;
            p_dept := NULL;
            p_salary := 0;
            p_bonus := 0;
    END get_employee_summary;

    FUNCTION get_grade_description (p_grade IN VARCHAR2)
        RETURN VARCHAR2
    IS
        v_result   VARCHAR2 (50);
    BEGIN
        -- Use CASE instead of DECODE (works in PL/SQL)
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
        WHEN OTHERS
        THEN
            RETURN 'Unknown';
    END get_grade_description;

    PROCEDURE export_table_data (p_table_name   IN VARCHAR2,
                                 p_file_name    IN VARCHAR2)
    IS
        v_sql     VARCHAR2 (1000);
        v_count   NUMBER;
    BEGIN
        -- Check table exists (EXECUTE IMMEDIATE with SELECT)
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || p_table_name
            INTO v_count;

        IF v_count = 0
        THEN
            RAISE_APPLICATION_ERROR (-20031,
                                     'Table ' || p_table_name || ' is empty');
        END IF;

        -- Dynamic SQL for export (UTL_FILE not in PostgreSQL)
        v_sql := 'SELECT * FROM ' || p_table_name;

        -- Log the export
        audit_log_pkg.log_action (p_table_name,
                                  'EXPORT',
                                  USER,
                                  v_count);

        -- Dynamic cursor
        EXECUTE IMMEDIATE v_sql;
    EXCEPTION
        WHEN OTHERS
        THEN
            RAISE_APPLICATION_ERROR (-20032, 'Export failed: ' || SQLERRM);
    END export_table_data;
END hr_analytics_pkg;
/


CREATE OR REPLACE PACKAGE BODY hr_compensation_pkg
AS
    FUNCTION calculate_bonus (p_emp_id          IN VARCHAR2,
                              p_bonus_percent   IN NUMBER)
        RETURN NUMBER
    IS
        v_salary   NUMBER;
        v_bonus    NUMBER;
        v_count    NUMBER;
    BEGIN
        -- Check if employee exists
        SELECT COUNT (*)
          INTO v_count
          FROM employees
         WHERE employee_id = TO_NUMBER (p_emp_id);

        IF v_count = 0
        THEN
            RAISE_APPLICATION_ERROR (
                -20001,
                'Employee not found with ID: ' || p_emp_id);
        END IF;

        -- Get salary
        SELECT salary
          INTO v_salary
          FROM employees
         WHERE employee_id = TO_NUMBER (p_emp_id);

        -- Calculate bonus
        v_bonus := v_salary * (p_bonus_percent / 100);

        RETURN v_bonus;
    EXCEPTION
        WHEN NO_DATA_FOUND
        THEN
            RETURN 0;
        WHEN OTHERS
        THEN
            RAISE_APPLICATION_ERROR (-20002,
                                     'Error calculating bonus: ' || SQLERRM);
    END calculate_bonus;

    FUNCTION get_employee_compensation (p_emp_id   IN     NUMBER,
                                        p_salary      OUT NUMBER,
                                        p_bonus       OUT NUMBER)
        RETURN VARCHAR2
    IS
        v_emp_name   VARCHAR2 (100);
    BEGIN
        SELECT first_name || ' ' || last_name, salary, salary * 0.10
          INTO v_emp_name, p_salary, p_bonus
          FROM employees
         WHERE employee_id = p_emp_id;

        RETURN v_emp_name;
    EXCEPTION
        WHEN NO_DATA_FOUND
        THEN
            p_salary := 0;
            p_bonus := 0;
            RETURN 'Employee not found';
    END get_employee_compensation;

    PROCEDURE update_compensation (p_emp_id           IN NUMBER,
                                   p_effective_date   IN DATE,
                                   p_new_salary       IN NUMBER)
    IS
        v_old_salary   NUMBER;
        v_count        NUMBER;
    BEGIN
        -- Check employee exists
        SELECT COUNT (*)
          INTO v_count
          FROM employees
         WHERE employee_id = p_emp_id;

        IF v_count = 0
        THEN
            RAISE_APPLICATION_ERROR (-20003,
                                     'Employee ' || p_emp_id || ' not found');
        END IF;

        -- Get old salary
        SELECT salary
          INTO v_old_salary
          FROM employees
         WHERE employee_id = p_emp_id;

        -- Update salary
        UPDATE employees
           SET salary = p_new_salary
         WHERE employee_id = p_emp_id;

        -- Log the change (using DATE with time)
        INSERT INTO salary_history (employee_id,
                                    old_salary,
                                    new_salary,
                                    effective_date,
                                    created_date)
             VALUES (p_emp_id,
                     v_old_salary,
                     p_new_salary,
                     p_effective_date,
                     SYSDATE);

        COMMIT;
    EXCEPTION
        WHEN OTHERS
        THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR (-20004, 'Update failed: ' || SQLERRM);
    END update_compensation;

    PROCEDURE apply_annual_review (p_emp_id              IN NUMBER,
                                   p_performance_score   IN NUMBER)
    IS
        v_current_salary     NUMBER;
        v_new_salary         NUMBER;
        v_percent_increase   NUMBER;
        v_emp_status         VARCHAR2 (20);
    BEGIN
        -- Get current salary
        SELECT salary, status
          INTO v_current_salary, v_emp_status
          FROM employees
         WHERE employee_id = p_emp_id;

        -- Dynamic calculation based on score
        IF p_performance_score >= 5
        THEN
            v_percent_increase := 10;
        ELSIF p_performance_score >= 4
        THEN
            v_percent_increase := 5;
        ELSIF p_performance_score >= 3
        THEN
            v_percent_increase := 2;
        ELSE
            v_percent_increase := 0;
        END IF;

        v_new_salary := v_current_salary * (1 + v_percent_increase / 100);

        -- Update salary
        UPDATE employees
           SET salary = v_new_salary
         WHERE employee_id = p_emp_id;

        -- Use SYSDATE (timezone-sensitive)
        INSERT INTO review_history (employee_id,
                                    review_date,
                                    performance_score,
                                    old_salary,
                                    new_salary,
                                    percent_increase)
             VALUES (p_emp_id,
                     SYSDATE,
                     p_performance_score,
                     v_current_salary,
                     v_new_salary,
                     v_percent_increase);

        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND
        THEN
            RAISE_APPLICATION_ERROR (-20005, 'Employee not found');
        WHEN OTHERS
        THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR (-20006, 'Review failed: ' || SQLERRM);
    END apply_annual_review;
END hr_compensation_pkg;
/


CREATE OR REPLACE PACKAGE BODY inventory_pkg
AS
    PROCEDURE upsert_inventory (p_product_id   IN NUMBER,
                                p_quantity     IN NUMBER,
                                p_location     IN VARCHAR2)
    IS
    BEGIN
        -- MERGE statement (SCT will flag this)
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
                        SYSDATE);

        COMMIT;
    EXCEPTION
        WHEN OTHERS
        THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR (-20020, 'Upsert failed: ' || SQLERRM);
    END upsert_inventory;

    FUNCTION get_low_stock_products (p_threshold IN NUMBER)
        RETURN SYS_REFCURSOR
    IS
        v_cursor   SYS_REFCURSOR;
    BEGIN
        -- BULK COLLECT example (using cursor)
        OPEN v_cursor FOR   SELECT product_id,
                                   product_name,
                                   quantity,
                                   reorder_level
                              FROM inventory
                             WHERE quantity < p_threshold
                          ORDER BY quantity ASC;

        RETURN v_cursor;
    EXCEPTION
        WHEN OTHERS
        THEN
            RAISE_APPLICATION_ERROR (-20021,
                                     'Failed to get low stock: ' || SQLERRM);
    END get_low_stock_products;

    PROCEDURE batch_update_prices (p_percent_increase IN NUMBER)
    IS
        TYPE product_list IS TABLE OF NUMBER
            INDEX BY PLS_INTEGER;

        v_products   product_list;
    BEGIN
        -- BULK COLLECT into array
        SELECT product_id
          BULK COLLECT INTO v_products
          FROM inventory
         WHERE last_updated < SYSDATE - 90;

        -- FORALL bulk DML
        FORALL i IN 1 .. v_products.COUNT
            UPDATE inventory
               SET price = price * (1 + p_percent_increase / 100),
                   price_updated = SYSDATE
             WHERE product_id = v_products (i);

        -- Log how many were updated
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
                 WHERE product_id = v_products (i);

        COMMIT;
    EXCEPTION
        WHEN OTHERS
        THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR (-20022,
                                     'Batch update failed: ' || SQLERRM);
    END batch_update_prices;

    PROCEDURE log_inventory_change (p_product_id   IN NUMBER,
                                    p_old_qty      IN NUMBER,
                                    p_new_qty      IN NUMBER)
    IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO inventory_audit (audit_id,
                                     product_id,
                                     old_quantity,
                                     new_quantity,
                                     change_date)
             VALUES (inventory_audit_seq.NEXTVAL,
                     p_product_id,
                     p_old_qty,
                     p_new_qty,
                     SYSDATE);

        COMMIT;
    EXCEPTION
        WHEN OTHERS
        THEN
            ROLLBACK;
    END log_inventory_change;
END inventory_pkg;
/