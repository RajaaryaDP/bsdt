-- ========================================================================
-- 2: Membuat Function full_name
-- Alur:
-- 1. Header menerima 2 parameter IN (p_last_name, p_first_name) dengan %TYPE
--    dan wajib punya klausa RETURN VARCHAR2 (tanpa batas ukuran).
-- 2. Di BEGIN: pernyataan RETURN menggabungkan p_last_name || ', ' ||
--    p_first_name lalu mengembalikan 1 nilai string berformat "Last, First".
-- ========================================================================
CREATE OR REPLACE FUNCTION full_name (
    p_last_name  IN employees.last_name%TYPE,
    p_first_name IN employees.first_name%TYPE
) RETURN VARCHAR2 IS
BEGIN
    RETURN p_last_name || ', ' || p_first_name;
END full_name;

-- ========================================================================
-- 2a: Uji full_name Menggunakan Variabel Lokal
-- Alur:
-- 1. Deklarasi variabel lokal v_full_name VARCHAR2(50).
-- 2. Panggil full_name('Smith', 'Joe') sebagai ekspresi assignment (:=),
--    hasil 'Smith, Joe' disimpan ke v_full_name lalu dicetak DBMS_OUTPUT.
-- ========================================================================
DECLARE
    v_full_name VARCHAR2(50);
BEGIN
    v_full_name := full_name('Smith', 'Joe');
    DBMS_OUTPUT.PUT_LINE(v_full_name);
END;

-- ========================================================================
-- 2b: Uji full_name Langsung di Dalam DBMS_OUTPUT.PUT_LINE
-- Alur:
-- 1. Tanpa DECLARE dan tanpa variabel lokal, function langsung dipanggil
--    sebagai argumen di dalam subprogram DBMS_OUTPUT.PUT_LINE(...).
-- 2. Output tetap "Smith, Joe".
-- ========================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE(full_name('Smith', 'Joe'));
END;

-- ========================================================================
-- 2c: Memanggil full_name di Dalam Statement SELECT (Department 50)
-- Alur:
-- 1. Function dipanggil langsung di daftar kolom SELECT seperti single-row
--    function bawaan Oracle, dieksekusi 1 kali untuk tiap baris karyawan
--    departemen 50 (5 baris: Mourgos, Rajs, Davies, Matos, Vargas).
-- 2. Valid di SQL karena hanya pakai parameter IN, return tipe SQL
--    (VARCHAR2), dan tidak melakukan DML/side effect.
-- ========================================================================
SELECT first_name,
       last_name,
       full_name(last_name, first_name) AS "Full Name"
FROM employees
WHERE department_id = 50;

-- ========================================================================
-- 3: Membuat Function divide (Dibulatkan 2 Angka Desimal)
-- Alur:
-- 1. Menerima 2 input NUMBER (p_num1, p_num2) dan RETURN NUMBER.
-- 2. Di BEGIN: membagi p_num1 / p_num2 lalu membulatkan 2 desimal dengan
--    ROUND(..., 2) dan langsung mengembalikan hasilnya.
-- ========================================================================
CREATE OR REPLACE FUNCTION divide (
    p_num1 IN NUMBER,
    p_num2 IN NUMBER
) RETURN NUMBER IS
BEGIN
    RETURN ROUND(p_num1 / p_num2, 2);
END divide;

-- ========================================================================
-- 3a: Uji divide dengan (50, 2) dan (25, 3)
-- (Catatan di APEX SQL Commands: jalankan satu blok BEGIN..END per Run)
-- Alur:
-- 1. Blok 1: divide(50, 2) -> 50 / 2 = 25 -> tampil "50 / 2 = 25".
-- 2. Blok 2: divide(25, 3) -> 25 / 3 = 8.3333... -> dibulatkan 2 desimal
--    menjadi 8.33 -> tampil "25 / 3 = 8.33".
-- ========================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('50 / 2 = ' || divide(50, 2));
END;

BEGIN
    DBMS_OUTPUT.PUT_LINE('25 / 3 = ' || divide(25, 3));
END;

-- ========================================================================
-- 3b: Uji divide dengan (16, 0) - Sebelum Exception Handler
-- Alur:
-- 1. Di dalam function terjadi operasi 16 / 0.
-- 2. Karena belum ada penanganan exception, eksekusi GAGAL dengan runtime
--    error ORA-01476 ("divisor is equal to zero").
-- ========================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('16 / 0 = ' || divide(16, 0));
END;

-- ========================================================================
-- 3c: Modifikasi divide dengan Exception Handler ZERO_DIVIDE
-- Alur:
-- 1. Menambahkan blok EXCEPTION: WHEN ZERO_DIVIDE THEN RETURN 0;.
-- 2. Membuktikan pernyataan RETURN boleh berada di bagian EXCEPTION,
--    sehingga pembagian dengan 0 tidak error melainkan mengembalikan 0.
-- ========================================================================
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

-- ========================================================================
-- 3d: Uji Ulang divide dengan (16, 0) - Sesudah Exception Handler
-- Alur:
-- 1. Pembagian 16 / 0 memicu ZERO_DIVIDE, ditangkap handler -> RETURN 0.
-- 2. Tidak error lagi, output tercetak bersih: "16 / 0 = 0".
-- ========================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('16 / 0 = ' || divide(16, 0));
END;

-- ========================================================================
-- 5: Perbandingan Procedure (get_country_name_proc) vs Function (get_country_name_func)
-- Alur:
-- 1. Tabel disesuaikan ke wf_countries agar ID 2 (Canada) cocok dengan
--    SQL_Schema.sql (tabel countries HR memakai kode CHAR(2)).
-- 2. Keduanya mengambil country_name yang sama: procedure mengembalikan
--    lewat parameter OUT (p_country_name), sedangkan function lewat RETURN.
-- 3. Karena hanya mengembalikan 1 nilai, bentuk function lebih unggul
--    karena bisa dipanggil langsung di SELECT maupun ekspresi PL/SQL.
-- ========================================================================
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

-- ========================================================================
-- 5c: Pengujian Validitas 5 Cara Pemanggilan (Call 1 s.d. Call 5)
-- Alur:
-- - Call 1: VALID -> procedure dipanggil sebagai statement PL/SQL mandiri
--   dengan 2 argumen (IN & OUT) -> output "Call 1: Canada".
-- - Call 2: VALID -> function dipanggil sebagai ekspresi assignment (:=)
--   dan hasil return masuk ke v_country_name -> output "Call 2: Canada".
-- ========================================================================
DECLARE
    v_country_id   wf_countries.country_id%TYPE := 2;
    v_country_name wf_countries.country_name%TYPE;
BEGIN
    get_country_name_proc(v_country_id, v_country_name); -- Call 1 (VALID)
    DBMS_OUTPUT.PUT_LINE('Call 1: ' || v_country_name);

    v_country_name := get_country_name_func(v_country_id); -- Call 2 (VALID)
    DBMS_OUTPUT.PUT_LINE('Call 2: ' || v_country_name);
END;

-- Call 3: INVALID (ERROR) -> procedure tidak mengembalikan nilai sehingga
-- tidak bisa dipakai di sebelah kanan := (ekspresi) dan kurang 1 argumen.
DECLARE
    v_country_id   wf_countries.country_id%TYPE := 2;
    v_country_name wf_countries.country_name%TYPE;
BEGIN
    v_country_name := get_country_name_proc(v_country_id); -- Call 3 (INVALID)
END;

-- Call 4: INVALID (ERROR) -> procedure tidak boleh dipanggil di dalam
-- statement SQL SELECT (hanya function yang bisa) dan kurang 1 argumen.
SELECT get_country_name_proc(country_id)
FROM wf_countries;

-- Call 5: VALID -> function hanya pakai parameter IN, return VARCHAR2, dan
-- tanpa DML sehingga dapat dipanggil di SELECT (tampil 244 nama negara).
SELECT get_country_name_func(country_id)
FROM wf_countries;

-- ========================================================================
-- 7: Membuat Function reverse_string (Membalik Urutan Karakter)
-- Alur:
-- 1. Menerima p_str IN VARCHAR2, mendeklarasikan v_reversed VARCHAR2(4000)
--    untuk menampung string terbalik.
-- 2. Pengaman NULL: IF p_str IS NULL THEN RETURN NULL; mencegah error
--    ORA-06502 jika input kosong (karena LENGTH(NULL) bernilai NULL).
-- 3. Loop mundur FOR i IN REVERSE 1 .. LENGTH(p_str) LOOP membaca input
--    1 karakter per iterasi dari belakang pakai SUBSTR(p_str, i, 1) lalu
--    digabungkan ke v_reversed.
--    Contoh tracing 'Smith' (panjang 5):
--    i=5:'h' -> i=4:'ht' -> i=3:'hti' -> i=2:'htim' -> i=1:'htimS'.
-- 4. RETURN v_reversed mengembalikan hasil string yang sudah dibalik.
-- ========================================================================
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

-- ========================================================================
-- 8: Uji reverse_string di Statement SELECT
-- Alur:
-- 1. Query 1: membalik kolom last_name seluruh 20 karyawan di employees
--    (contoh: King -> gniK, Kochhar -> rahchoK).
-- 2. Query 2: membalik kolom country_name 4 negara di tabel countries HR
--    (Canada -> adanaC, Germany -> ynamreG, dst.).
-- 3. Query 3 (alternatif): membalik 244 nama negara di tabel wf_countries.
-- ========================================================================
SELECT last_name, reverse_string(last_name)
FROM employees;

SELECT country_name, reverse_string(country_name)
FROM countries;

SELECT country_name, reverse_string(country_name)
FROM wf_countries;
