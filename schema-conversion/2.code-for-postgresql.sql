-- ------------ Write CREATE-FUNCTION-stage scripts -----------

CREATE OR REPLACE FUNCTION demo_hr.audit_log_pkg$extract_table_name(IN p_full_name TEXT)
RETURNS TEXT
LANGUAGE plpgsql
AS
$BODY$
DECLARE
    v_pos int;
    v_result text;
BEGIN
    v_pos := strpos(p_full_name, '.');

    IF v_pos > 0 THEN
        v_result := substr(p_full_name, v_pos + 1);
    ELSE
        v_result := p_full_name;
    END IF;
    RETURN v_result;
EXCEPTION
	WHEN others THEN
		RETURN NULL;
END;
$BODY$;

CREATE OR REPLACE FUNCTION demo_hr.audit_log_pkg$get_user_actions(IN p_user TEXT, IN p_days INT)
RETURNS REFCURSOR
LANGUAGE plpgsql
AS
$BODY$
DECLARE
    v_cursor REFCURSOR;
BEGIN
    OPEN v_cursor FOR
    SELECT
        log_id, table_name, action, action_date, record_id
        FROM demo_hr.audit_log
        WHERE user_name = p_user AND action_date >= CURRENT_TIMESTAMP - (p_days * INTERVAL '1 day')
        ORDER BY action_date DESC;
    RETURN v_cursor;
END;
$BODY$;

CREATE OR REPLACE FUNCTION demo_hr.hr_analytics_pkg$get_department_stats(IN p_department_id int)
RETURNS REFCURSOR
LANGUAGE plpgsql
AS
$BODY$
DECLARE
    v_cursor REFCURSOR;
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
    RETURN v_cursor;
EXCEPTION
	WHEN others THEN
		RAISE EXCEPTION USING ERRCODE= 'P0001', message = CONCAT_WS('', 'ORA-20030: Stats failed: ', SQLERRM);
END;
$BODY$;

CREATE OR REPLACE FUNCTION demo_hr.hr_analytics_pkg$get_grade_description(IN p_grade TEXT)
RETURNS TEXT
LANGUAGE plpgsql
AS
$BODY$
DECLARE
    v_result TEXT;
BEGIN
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
$BODY$;

CREATE OR REPLACE FUNCTION demo_hr.hr_compensation_pkg$calculate_bonus(IN p_emp_id int, IN p_bonus_percent DOUBLE PRECISION)
RETURNS DOUBLE PRECISION
LANGUAGE plpgsql
AS
$BODY$
DECLARE
    v_salary DOUBLE PRECISION;
    v_bonus NUMERIC(10,2);
BEGIN
    /* Get salary */
    SELECT
        salary
        INTO STRICT v_salary
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;
    /* Calculate bonus */
    v_bonus := v_salary * (p_bonus_percent / 100);
    RETURN v_bonus;
EXCEPTION
	WHEN no_data_found THEN
		RAISE EXCEPTION USING ERRCODE = 'P0001', message = CONCAT_WS('', 'ORA-20001: Employee not found with ID: ', p_emp_id);
	WHEN others THEN
		RAISE EXCEPTION USING ERRCODE = 'P0001',  message = CONCAT_WS('', 'ORA-20002: Error calculating bonus: ', SQLERRM);
END;
$BODY$;

CREATE OR REPLACE FUNCTION demo_hr.hr_compensation_pkg$get_employee_compensation(IN p_emp_id INT, OUT p_salary DOUBLE PRECISION, OUT p_bonus DOUBLE PRECISION, OUT p_result TEXT)
LANGUAGE plpgsql
AS
$BODY$
DECLARE
    v_emp_name TEXT;
BEGIN
    SELECT
        CONCAT_WS('', first_name, ' ', last_name), salary, salary * 0.10
        INTO STRICT v_emp_name, p_salary, p_bonus
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;
    p_result := v_emp_name;
    RETURN;
EXCEPTION
	WHEN no_data_found THEN
		p_salary := 0;
		p_bonus := 0;
		p_result := 'Employee not found';
            RETURN;
END;
$BODY$;

CREATE OR REPLACE FUNCTION demo_hr.inventory_pkg$get_low_stock_products(IN p_threshold DOUBLE PRECISION)
RETURNS REFCURSOR
LANGUAGE plpgsql
AS
$BODY$
DECLARE
    v_cursor REFCURSOR;
BEGIN
    OPEN v_cursor FOR
    SELECT
        product_id, product_name, quantity, reorder_level
        FROM demo_hr.inventory
        WHERE quantity < p_threshold
        ORDER BY quantity ASC;
    RETURN v_cursor;
EXCEPTION
	WHEN others THEN
		RAISE EXCEPTION USING ERRCODE = 'P0001', message = CONCAT_WS('', 'ORA-20021: Failed to get low stock: ', SQLERRM);
			
END;
$BODY$;


CREATE OR REPLACE FUNCTION demo_hr.secure_employees_trg()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    CALL demo_hr.secure_dml();
    RETURN NULL;  -- statement-level trigger; return value is ignored
END;
$$;

CREATE OR REPLACE FUNCTION demo_hr.update_job_history_trg()
RETURNS trigger
LANGUAGE plpgsql
AS $BODY$
BEGIN
    CALL demo_hr.add_job_history(
        OLD.employee_id,
        OLD.hire_date,
        clock_timestamp()::TIMESTAMP,
        OLD.job_id,
        OLD.department_id
    );
    RETURN NEW;
END;
$BODY$;

-- ------------ Write CREATE-PROCEDURE-stage scripts -----------



CREATE OR REPLACE PROCEDURE demo_hr.add_job_history(IN p_emp_id int, IN p_start_date TIMESTAMP WITHOUT TIME ZONE, IN p_end_date TIMESTAMP WITHOUT TIME ZONE, IN p_job_id TEXT, IN p_department_id int)
LANGUAGE plpgsql
AS 
$BODY$
BEGIN
    INSERT INTO demo_hr.job_history (employee_id, start_date, end_date, job_id, department_id)
    VALUES (p_emp_id, p_start_date, p_end_date, p_job_id, p_department_id);
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.audit_log_pkg$log_action(IN p_table_name TEXT, IN p_action TEXT, IN p_user TEXT, IN p_record_id int)
LANGUAGE plpgsql
AS 
$BODY$
DECLARE
    v_log_id int;
BEGIN
    SELECT
        nextval('demo_hr.audit_log_seq')
        INTO STRICT v_log_id;
		
    INSERT INTO demo_hr.audit_log (log_id, table_name, action, user_name, record_id, action_date, ip_address)
    VALUES (v_log_id, p_table_name, p_action, COALESCE(p_user, SESSION_USER), p_record_id, clock_timestamp(), inet_client_addr());
    
	-- COMMIT intentionally omitted: a procedure with an exception handler
    -- cannot end the transaction; control stays with the caller.
EXCEPTION
	WHEN others THEN
		-- ROLLBACK intentionally omitted: a procedure with an exception handler
		RAISE EXCEPTION 'ORA-20010: Logging failed: %', SQLERRM USING ERRCODE = 'P0001';
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.audit_log_pkg$purge_old_logs(IN p_days INT)
LANGUAGE plpgsql
AS 
$BODY$
DECLARE
    v_count DOUBLE PRECISION;
BEGIN

    EXECUTE 'DELETE FROM demo_hr.audit_log WHERE action_date < clock_timestamp() - ($1 || '' days'')::INTERVAL'
        USING p_days;
		
    GET DIAGNOSTICS v_count = ROW_COUNT;

    CALL demo_hr.audit_log_pkg$log_action('AUDIT_LOG', 'PURGE', 'SYSTEM', v_count);
    
EXCEPTION
	WHEN others THEN
		RAISE EXCEPTION 'ORA-20011: Purge failed: %', SQLERRM USING ERRCODE = 'P0001';
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.hr_analytics_pkg$export_table_data(IN p_table_name TEXT, IN p_file_name TEXT)
LANGUAGE plpgsql
AS 
$BODY$
DECLARE
    v_sql TEXT;
    v_count INT;
BEGIN

    EXECUTE format('SELECT COUNT(*) FROM %I', p_table_name) INTO STRICT v_count;

    IF v_count = 0 THEN
        RAISE EXCEPTION 'ORA-20031: Table % is empty', p_table_name USING ERRCODE = 'P0001';
    END IF;
	
	CALL demo_hr.audit_log_pkg$log_action(p_table_name, 'EXPORT', SESSION_USER, v_count);

	EXECUTE format('COPY (SELECT * FROM %I) TO %L WITH (FORMAT csv, HEADER true)',
                    p_table_name, p_file_name);
EXCEPTION
	WHEN others THEN
		RAISE EXCEPTION 'ORA-20032: Export failed: %', SQLERRM USING ERRCODE = 'P0001';
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.hr_analytics_pkg$get_employee_summary(IN p_emp_id DOUBLE PRECISION, OUT p_name TEXT, OUT p_dept TEXT, OUT p_salary DOUBLE PRECISION, OUT p_bonus DOUBLE PRECISION)
LANGUAGE plpgsql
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
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.hr_compensation_pkg$apply_annual_review(IN p_emp_id INT, IN p_performance_score DOUBLE PRECISION)
LANGUAGE plpgsql
AS 
$BODY$
DECLARE
    v_current_salary DOUBLE PRECISION;
    v_new_salary DOUBLE PRECISION;
    v_percent_increase DOUBLE PRECISION;
    v_emp_status CHARACTER VARYING(20);
BEGIN
    SELECT
        salary, status
        INTO STRICT v_current_salary, v_emp_status
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;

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

    UPDATE demo_hr.employees
    SET salary = v_new_salary
        WHERE employee_id = p_emp_id;

    INSERT INTO demo_hr.review_history (employee_id, review_date, performance_score, old_salary, new_salary, percent_increase)
    VALUES (p_emp_id, clock_timestamp(), p_performance_score, v_current_salary, v_new_salary, v_percent_increase);

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		RAISE EXCEPTION 'ORA-20005: Employee not found' USING ERRCODE = 'P0002';
	WHEN OTHERS THEN
		RAISE EXCEPTION 'ORA-20006: Review failed: %', SQLERRM USING ERRCODE = 'P0001';
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.hr_compensation_pkg$update_compensation(IN p_emp_id DOUBLE PRECISION, IN p_effective_date TIMESTAMP WITHOUT TIME ZONE, IN p_new_salary DOUBLE PRECISION)
LANGUAGE plpgsql
AS 
$BODY$
DECLARE
    v_old_salary DOUBLE PRECISION;
    v_count DOUBLE PRECISION;
BEGIN
    SELECT
        COUNT(*)
        INTO STRICT v_count
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;

    IF v_count = 0 THEN
        RAISE EXCEPTION 'ORA-20003: Employee % not found', p_emp_id USING ERRCODE = 'P0001';
    END IF;

    SELECT
        salary
        INTO STRICT v_old_salary
        FROM demo_hr.employees
        WHERE employee_id = p_emp_id;

    UPDATE demo_hr.employees
    SET salary = p_new_salary
        WHERE employee_id = p_emp_id;

    INSERT INTO demo_hr.salary_history (employee_id, old_salary, new_salary, effective_date, created_date)
    VALUES (p_emp_id, v_old_salary, p_new_salary, p_effective_date, clock_timestamp());
	
EXCEPTION
	WHEN others THEN
		RAISE EXCEPTION 'ORA-20004: Update failed: %', SQLERRM USING ERRCODE = 'P0001';
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.inventory_pkg$batch_update_prices(IN p_percent_increase DOUBLE PRECISION)
LANGUAGE plpgsql
AS 
$BODY$
DECLARE
    v_cutoff TIMESTAMP := clock_timestamp() - INTERVAL '90 days';
BEGIN
    INSERT INTO demo_hr.price_history (product_id, old_price, new_price, update_date)
    SELECT product_id,
           price,
           price * (1 + p_percent_increase / 100::NUMERIC),
           clock_timestamp()
      FROM demo_hr.inventory
     WHERE last_updated < v_cutoff;

    UPDATE demo_hr.inventory
       SET price = price * (1 + p_percent_increase / 100::NUMERIC),
           price_updated = clock_timestamp()
     WHERE last_updated < v_cutoff;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'ORA-20022: Batch update failed: %', SQLERRM USING ERRCODE = 'P0001';
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.inventory_pkg$log_inventory_change(
    IN p_product_id DOUBLE PRECISION,
    IN p_old_qty DOUBLE PRECISION,
    IN p_new_qty DOUBLE PRECISION
)
LANGUAGE plpgsql
AS $BODY$
BEGIN
    PERFORM dblink_exec(
        'host=localhost port=5432 dbname=' || current_database() || ' user=postgres',
        format(
            'INSERT INTO demo_hr.inventory_audit (audit_id, product_id, old_quantity, new_quantity, change_date)
             VALUES (nextval(''demo_hr.inventory_audit_seq''), %L, %L, %L, clock_timestamp())',
            p_product_id, p_old_qty, p_new_qty
        )
    );
EXCEPTION
    WHEN OTHERS THEN
        NULL;  -- swallow errors, matching the Oracle original's WHEN OTHERS / ROLLBACK
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.inventory_pkg$upsert_inventory(
    IN p_product_id DOUBLE PRECISION,
    IN p_quantity DOUBLE PRECISION,
    IN p_location TEXT
)
LANGUAGE plpgsql
AS $BODY$
BEGIN
    INSERT INTO demo_hr.inventory (product_id, quantity, location, created_date, last_updated)
    VALUES (p_product_id, p_quantity, p_location, clock_timestamp(), clock_timestamp())
    ON CONFLICT (product_id, location)
    DO UPDATE SET quantity = EXCLUDED.quantity,
                  last_updated = clock_timestamp();
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'ORA-20020: Upsert failed: %', SQLERRM USING ERRCODE = 'P0001';
END;
$BODY$;

CREATE OR REPLACE PROCEDURE demo_hr.secure_dml()
LANGUAGE plpgsql
AS $BODY$
BEGIN
    IF to_char(clock_timestamp(), 'HH24:MI') NOT BETWEEN '08:00' AND '18:00'
       OR to_char(clock_timestamp(), 'DY') IN ('SAT', 'SUN') THEN
        RAISE EXCEPTION 'ORA-20205: You may only make changes during normal office hours'
            USING ERRCODE = 'P0003';
    END IF;
END;
$BODY$;

-- ------------ Write CREATE-TRIGGER-stage scripts -----------

CREATE OR REPLACE TRIGGER secure_employees
    BEFORE INSERT OR UPDATE OR DELETE
    ON demo_hr.employees
    FOR EACH STATEMENT
    EXECUTE FUNCTION demo_hr.secure_employees_trg();

CREATE OR REPLACE TRIGGER update_job_history
    AFTER UPDATE OF job_id, department_id
    ON demo_hr.employees
    FOR EACH ROW
    EXECUTE FUNCTION demo_hr.update_job_history_trg();

