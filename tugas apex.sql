-- ========================================================================
-- CATATAN UMUM TUGAS APEX (5 Soal Implicit Cursor FOR LOOP):
-- Semua soal memakai anonymous block dengan pola FOR r IN (SELECT ...) LOOP.
-- Keunggulan Cursor FOR LOOP di Oracle PL/SQL:
-- - Variabel record r otomatis dideklarasikan (tidak butuh blok DECLARE).
-- - Oracle otomatis membuka cursor (OPEN), mengambil tiap baris ke r (FETCH),
--   menjalankan DBMS_OUTPUT.PUT_LINE, lalu menutup cursor (CLOSE) otomatis.
-- ========================================================================

-- ========================================================================
-- 1: Menampilkan Nama Lengkap & Gaji Karyawan Department 50
-- Alur:
-- 1. Query menggabungkan first_name dan last_name dengan spasi (|| ' ' ||)
--    diberi alias nama_lengkap, serta mengambil kolom salary dari employees.
-- 2. Filter WHERE department_id = 50 menyaring data sehingga hanya 5
--    karyawan departemen 50 (Shipping) yang masuk ke loop.
-- 3. Setiap iterasi mencetak r.nama_lengkap dan r.salary ke output.
-- ========================================================================
BEGIN
    FOR r IN (
        SELECT first_name || ' ' || last_name AS nama_lengkap,
               salary
        FROM employees
        WHERE department_id = 50
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Nama: ' || r.nama_lengkap || ' | Gaji: ' || r.salary);
    END LOOP;
END;

-- ========================================================================
-- 2: Menampilkan Nama Lengkap & Tanggal Masuk Semua Karyawan
-- Alur:
-- 1. Query membaca seluruh 20 baris tabel employees (tanpa WHERE).
-- 2. Kolom hire_date (bertipe DATE) diubah menjadi format teks rapi
--    'DD-MON-YYYY' memakai fungsi TO_CHAR (contoh: 17-JUN-1987) dengan
--    alias tgl_masuk.
-- 3. Loop mencetak r.nama_lengkap dan r.tgl_masuk untuk setiap karyawan.
-- ========================================================================
--2
BEGIN
    FOR r IN (
        SELECT first_name || ' ' || last_name AS nama_lengkap,
               TO_CHAR(hire_date, 'DD-MON-YYYY') AS tgl_masuk
        FROM employees
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Nama: ' || r.nama_lengkap || ' | Tanggal Masuk: ' || r.tgl_masuk);
    END LOOP;
END;

-- ========================================================================
-- 3: Menampilkan Nama Departemen & Negaranya (INNER JOIN 3 Tabel)
-- Alur:
-- 1. Tabel departments tidak punya kolom negara secara langsung, sehingga
--    query menggabungkan 3 tabel berantai dengan INNER JOIN:
--    departments (d) -> locations (l) lewat location_id,
--    lalu locations (l) -> countries (c) lewat country_id.
-- 2. Mengambil d.department_name dan c.country_name (8 departemen).
-- 3. Loop mencetak nama departemen beserta nama negaranya.
-- ========================================================================
--3
BEGIN
    FOR r IN (
        SELECT d.department_name,
               c.country_name
        FROM departments d
        JOIN locations l ON d.location_id = l.location_id
        JOIN countries c ON l.country_id = c.country_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Department: ' || r.department_name || ' | Negara: ' || r.country_name);
    END LOOP;
END;

-- ========================================================================
-- 4: Menampilkan Nama Karyawan & Nama Jabatannya (INNER JOIN 2 Tabel)
-- Alur:
-- 1. Query melakukan INNER JOIN antara employees (e) dan jobs (j) lewat
--    kolom kunci e.job_id = j.job_id untuk mendapatkan nama jabatan lengkap
--    (job_title), bukan sekadar kode job_id.
-- 2. Loop berjalan 20 kali dan mencetak nama lengkap karyawan beserta
--    jabatannya (contoh: Steven King | President).
-- ========================================================================
--4
BEGIN
    FOR r IN (
        SELECT e.first_name || ' ' || e.last_name AS nama_lengkap,
               j.job_title
        FROM employees e
        JOIN jobs j ON e.job_id = j.job_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Nama: ' || r.nama_lengkap || ' | Jabatan: ' || r.job_title);
    END LOOP;
END;

-- ========================================================================
-- 5: Menghitung Jumlah Riwayat Jabatan Tiap Karyawan (LEFT JOIN + GROUP BY)
-- Alur:
-- 1. Memakai LEFT JOIN (bukan INNER JOIN) antara employees (e) dan
--    job_history (jh) lewat employee_id, agar karyawan yang belum pernah
--    pindah jabatan TETAP tampil dengan hitungan 0 (tidak hilang).
-- 2. Memakai COUNT(jh.job_id) (bukan COUNT(*)) supaya baris kosong dari
--    LEFT JOIN dihitung 0, bukan 1.
-- 3. GROUP BY e.employee_id, e.first_name, e.last_name mengelompokkan
--    hitungan per karyawan (pakai employee_id agar aman jika ada nama sama).
-- 4. ORDER BY jumlah_jabatan DESC mengurutkan dari riwayat terbanyak ke 0.
-- 5. Loop mencetak nama lengkap beserta jumlah riwayat jabatannya.
-- ========================================================================
--5
BEGIN
    FOR r IN (
        SELECT e.first_name || ' ' || e.last_name AS nama_lengkap,
               COUNT(jh.job_id) AS jumlah_jabatan
        FROM employees e
        LEFT JOIN job_history jh ON e.employee_id = jh.employee_id
        GROUP BY e.employee_id, e.first_name, e.last_name
        ORDER BY jumlah_jabatan DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('Nama: ' || r.nama_lengkap || ' | Jumlah Jabatan: ' || r.jumlah_jabatan);
    END LOOP;
END;
