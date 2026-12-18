-- Vocabulary
-- 1. User-defined function

-- Setup tabel
CREATE TABLE f_emps
    AS SELECT employee_id, last_name, salary, department_id
    FROM employees;

CREATE TABLE f_depts
    AS SELECT department_id, department_name
    FROM departments;

-- 1
CREATE OR REPLACE FUNCTION sal_increase (
    p_salary       f_emps.salary%TYPE,
    p_percent_incr NUMBER
) RETURN NUMBER IS
BEGIN
    RETURN (p_salary + (p_salary * p_percent_incr / 100));
END sal_increase;

SELECT last_name, salary, sal_increase(salary, 5)
FROM f_emps;

-- tanpa function
SELECT last_name, salary, salary + (salary * 5 / 100) AS increased_salary
FROM f_emps
WHERE (salary + (salary * 5 / 100)) > 10000;

-- pakai function
SELECT last_name, salary, sal_increase(salary, 5) AS increased_salary
FROM f_emps
WHERE sal_increase(salary, 5) > 10000;

-- Lebih baik yang pakai function karena kodenya lebih ringkas, mudah dibaca,
-- tidak mengulang rumus yang sama, dan kalau rumusnya berubah cukup ubah di function saja.

-- 2
-- 1. Column-list pada SELECT
-- 2. Klausa WHERE dan HAVING
-- 3. Klausa ORDER BY dan GROUP BY
-- 4. Klausa VALUES pada INSERT
-- 5. Klausa SET pada UPDATE

-- 3
SELECT last_name, salary, sal_increase(salary, 5) AS increased_salary
FROM f_emps
WHERE sal_increase(salary, 5) > 10000
ORDER BY sal_increase(salary, 5) DESC;

-- 4
SELECT department_id,
       SUM(salary) AS total_salary,
       SUM(sal_increase(salary, 5)) AS increased_total_salary
FROM f_emps
GROUP BY department_id
HAVING SUM(sal_increase(salary, 5)) > 20000;

-- 5
CREATE OR REPLACE FUNCTION check_dept (
    p_dept_id f_depts.department_id%TYPE
) RETURN BOOLEAN IS
    v_dept_id f_depts.department_id%TYPE;
BEGIN
    SELECT department_id
    INTO v_dept_id
    FROM f_depts
    WHERE department_id = p_dept_id;
    RETURN TRUE;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN FALSE;
END check_dept;

-- Tidak bisa dipakai di SQL karena tipe return-nya BOOLEAN (tipe khusus PL/SQL, bukan tipe SQL).
-- Bisa dipakai di PL/SQL (misalnya dalam pernyataan IF) karena BOOLEAN valid di PL/SQL.

-- 6
CREATE OR REPLACE PROCEDURE insert_emp (
    p_emp_id    IN f_emps.employee_id%TYPE,
    p_last_name IN f_emps.last_name%TYPE,
    p_salary    IN f_emps.salary%TYPE,
    p_dept_id   IN f_emps.department_id%TYPE
) IS
BEGIN
    IF check_dept(p_dept_id) THEN
        INSERT INTO f_emps (employee_id, last_name, salary, department_id)
        VALUES (p_emp_id, p_last_name, p_salary, p_dept_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Department ID ' || p_dept_id || ' does not exist.');
    END IF;
END insert_emp;

-- 7
BEGIN
    insert_emp(800, 'Jokinen', 5000, 750);
END;

-- Data tidak masuk ke f_emps dan muncul pesan error, karena department_id 750
-- belum ada di f_depts sehingga check_dept mengembalikan FALSE.

-- 8
CREATE OR REPLACE PROCEDURE insert_emp (
    p_emp_id    IN f_emps.employee_id%TYPE,
    p_last_name IN f_emps.last_name%TYPE,
    p_salary    IN f_emps.salary%TYPE,
    p_dept_id   IN f_emps.department_id%TYPE
) IS
BEGIN
    IF NOT check_dept(p_dept_id) THEN
        INSERT INTO f_depts (department_id, department_name)
        VALUES (p_dept_id, 'Temporary');
    END IF;

    INSERT INTO f_emps (employee_id, last_name, salary, department_id)
    VALUES (p_emp_id, p_last_name, p_salary, p_dept_id);
END insert_emp;

BEGIN
    insert_emp(800, 'Jokinen', 5000, 750);
END;

-- 9
SELECT *
FROM f_depts
WHERE department_id = 750;

SELECT *
FROM f_emps
WHERE employee_id = 800;

-- 10
CREATE OR REPLACE FUNCTION get_sal (
    p_emp_id f_emps.employee_id%TYPE
) RETURN NUMBER IS
    v_salary f_emps.salary%TYPE;
BEGIN
    SELECT salary
    INTO v_salary
    FROM f_emps
    WHERE employee_id = p_emp_id;
    RETURN v_salary;
END get_sal;

UPDATE f_emps
SET department_id = 50
WHERE get_sal(employee_id) > 10000;

-- Terjadi error ORA-04091 (mutating table), karena function yang dipanggil dari
-- perintah UPDATE tidak boleh melakukan SELECT/DML pada tabel yang sama (f_emps).

-- 11
CREATE OR REPLACE FUNCTION upd_sal (
    p_emp_id f_emps.employee_id%TYPE
) RETURN NUMBER IS
    v_salary f_emps.salary%TYPE;
BEGIN
    SELECT salary
    INTO v_salary
    FROM f_emps
    WHERE employee_id = p_emp_id;

    v_salary := v_salary * 2;

    UPDATE f_emps
    SET salary = v_salary
    WHERE employee_id = p_emp_id;

    RETURN v_salary;
END upd_sal;

SELECT employee_id, last_name, salary, upd_sal(employee_id)
FROM f_emps
WHERE employee_id = 100;

-- Function bisa dibuat, tapi saat SELECT dijalankan terjadi error ORA-14551
-- (cannot perform a DML operation inside a query) karena function yang dipanggil
-- dalam SELECT tidak boleh berisi perintah DML seperti UPDATE.
