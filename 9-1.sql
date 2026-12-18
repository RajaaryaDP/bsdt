-- 2
-- Membuat function full_name
CREATE OR REPLACE FUNCTION full_name (
    p_last_name  IN employees.last_name%TYPE,
    p_first_name IN employees.first_name%TYPE
) RETURN VARCHAR2 IS
BEGIN
    RETURN p_last_name || ', ' || p_first_name;
END full_name;

-- 2a
-- Uji function menggunakan variabel lokal
DECLARE
    v_full_name VARCHAR2(50);
BEGIN
    v_full_name := full_name('Smith', 'Joe');
    DBMS_OUTPUT.PUT_LINE(v_full_name);
END;

-- 2b
-- Uji function langsung di dalam DBMS_OUTPUT.PUT_LINE tanpa variabel lokal
BEGIN
    DBMS_OUTPUT.PUT_LINE(full_name('Smith', 'Joe'));
END;

-- 2c
-- Memanggil function full_name di dalam statement SELECT (department 50)
SELECT first_name,
       last_name,
       full_name(last_name, first_name) AS "Full Name"
FROM employees
WHERE department_id = 50;

-- 3
-- Membuat function divide (dibulatkan 2 angka desimal)
CREATE OR REPLACE FUNCTION divide (
    p_num1 IN NUMBER,
    p_num2 IN NUMBER
) RETURN NUMBER IS
BEGIN
    RETURN ROUND(p_num1 / p_num2, 2);
END divide;

-- 3a
-- Uji function dengan (50, 2) dan (25, 3)
BEGIN
    DBMS_OUTPUT.PUT_LINE('50 / 2 = ' || divide(50, 2));
END;

BEGIN
    DBMS_OUTPUT.PUT_LINE('25 / 3 = ' || divide(25, 3));
END;

-- 3b
-- Uji function dengan (16, 0) (menguji error ZERO_DIVIDE / ORA-01476)
BEGIN
    DBMS_OUTPUT.PUT_LINE('16 / 0 = ' || divide(16, 0));
END;

-- 3c
-- Modifikasi function divide untuk menangani exception ZERO_DIVIDE
CREATE OR REPLACE FUNCTION divide (
    p_num1 IN NUMBER,
    p_num2 IN NUMBER
) RETURN NUMBER IS
BEGIN
    RETURN ROUND(p_num1 / p_num2, 2);
EXCEPTION
    WHEN ZERO_DIVIDE THEN
        RETURN 0;
END divide;

-- 3d
-- Uji ulang function dengan (16, 0) setelah exception handler ditambahkan
BEGIN
    DBMS_OUTPUT.PUT_LINE('16 / 0 = ' || divide(16, 0));
END;

-- 5
-- (Disesuaikan ke tabel wf_countries agar cocok dengan country_id := 2 pada SQL_Schema.sql)
CREATE OR REPLACE PROCEDURE get_country_name_proc (
    p_country_id   IN  wf_countries.country_id%TYPE,
    p_country_name OUT wf_countries.country_name%TYPE
) IS
BEGIN
    SELECT country_name
    INTO p_country_name
    FROM wf_countries
    WHERE country_id = p_country_id;
END get_country_name_proc;

CREATE OR REPLACE FUNCTION get_country_name_func (
    p_country_id IN wf_countries.country_id%TYPE
) RETURN VARCHAR2 IS
    v_country_name wf_countries.country_name%TYPE;
BEGIN
    SELECT country_name
    INTO v_country_name
    FROM wf_countries
    WHERE country_id = p_country_id;
    RETURN v_country_name;
END get_country_name_func;

-- 5c
-- Call 1 & Call 2 (VALID)
DECLARE
    v_country_id   wf_countries.country_id%TYPE := 2;
    v_country_name wf_countries.country_name%TYPE;
BEGIN
    get_country_name_proc(v_country_id, v_country_name); -- Call 1 (VALID)
    DBMS_OUTPUT.PUT_LINE('Call 1: ' || v_country_name);

    v_country_name := get_country_name_func(v_country_id); -- Call 2 (VALID)
    DBMS_OUTPUT.PUT_LINE('Call 2: ' || v_country_name);
END;

-- Call 3 (INVALID - menguji error: procedure dipanggil sebagai ekspresi & kurang parameter)
DECLARE
    v_country_id   wf_countries.country_id%TYPE := 2;
    v_country_name wf_countries.country_name%TYPE;
BEGIN
    v_country_name := get_country_name_proc(v_country_id); -- Call 3 (INVALID)
END;

-- Call 4 (INVALID - menguji error: procedure tidak dapat dipanggil di dalam SELECT)
SELECT get_country_name_proc(country_id)
FROM wf_countries;

-- Call 5 (VALID - function dipanggil di dalam SELECT)
SELECT get_country_name_func(country_id)
FROM wf_countries;

-- 7
-- Membuat function reverse_string menggunakan SUBSTR di dalam loop
CREATE OR REPLACE FUNCTION reverse_string (
    p_str IN VARCHAR2
) RETURN VARCHAR2 IS
    v_reversed VARCHAR2(4000);
BEGIN
    IF p_str IS NULL THEN
        RETURN NULL;
    END IF;

    FOR i IN REVERSE 1 .. LENGTH(p_str) LOOP
        v_reversed := v_reversed || SUBSTR(p_str, i, 1);
    END LOOP;

    RETURN v_reversed;
END reverse_string;

-- 8
-- Uji function reverse_string pada tabel employees
SELECT last_name, reverse_string(last_name)
FROM employees;

-- Uji function reverse_string pada tabel countries (HR: 4 baris)
SELECT country_name, reverse_string(country_name)
FROM countries;

-- Alternatif jika ingin menguji pada tabel wf_countries (World Facts: 244 baris)
SELECT country_name, reverse_string(country_name)
FROM wf_countries;
