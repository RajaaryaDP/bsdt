-- ========================================================================
-- 2a: Membuat Procedure find_area_pop (IN, OUT, NO_DATA_FOUND)
-- Alur:
-- 1. Header punya 3 parameter formal:
--    - p_country_id (IN): menerima ID negara dari pemanggil (hanya dibaca).
--    - p_country_name (OUT) & p_population (OUT): wadah kosong untuk
--      mengirim nama negara dan populasi kembali ke pemanggil (pakai %TYPE
--      supaya tipe datanya otomatis sama dengan kolom tabel wf_countries).
-- 2. Di BEGIN: SELECT ... INTO mengambil country_name & population sesuai
--    p_country_id lalu menyimpannya ke 2 parameter OUT (tidak dicetak di sini).
-- 3. Di EXCEPTION: jika ID tidak ketemu (NO_DATA_FOUND), mencetak pesan
--    "Country with ID ... does not exist." dan parameter OUT tetap NULL.
-- ========================================================================

CREATE OR REPLACE PROCEDURE find_area_pop (
    p_country_id   IN  wf_countries.country_id%TYPE,
    p_country_name OUT wf_countries.country_name%TYPE,
    p_population   OUT wf_countries.population%TYPE
) IS
BEGIN
    SELECT country_name, population
    INTO p_country_name, p_population
    FROM wf_countries
    WHERE country_id = p_country_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Country with ID ' || p_country_id || ' does not exist.');
END find_area_pop;

-- ========================================================================
-- 2b: Menguji find_area_pop dengan country_id = 2 dan 10
-- (Catatan di APEX SQL Commands: jalankan satu blok DECLARE..END per sekali Run)
-- Alur Blok 1 (ID 2 - Canada):
-- 1. Deklarasi variabel penampung v_country_name & v_population (wajib
--    variabel untuk menerima parameter OUT).
-- 2. Panggil find_area_pop(2, ...) secara positional -> procedure mengisi
--    Canada dan 33098932 ke kedua variabel.
-- 3. Cek IF v_country_name IS NOT NULL -> TRUE -> cetak nama & populasi.
-- ========================================================================

DECLARE
    v_country_name wf_countries.country_name%TYPE;
    v_population   wf_countries.population%TYPE;
BEGIN
    find_area_pop(2, v_country_name, v_population);
    IF v_country_name IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Country Name : ' || v_country_name);
        DBMS_OUTPUT.PUT_LINE('Population   : ' || v_population);
    END IF;
END;

-- Alur Blok 2 (ID 10 - Tidak Ada):
-- 1. Panggil find_area_pop(10, ...) -> ID 10 tidak ada di wf_countries ->
--    masuk EXCEPTION NO_DATA_FOUND -> cetak "Country with ID 10 does not exist."
-- 2. Karena v_country_name tetap NULL, IF bernilai FALSE sehingga tidak
--    mencetak baris kosong.

DECLARE
    v_country_name wf_countries.country_name%TYPE;
    v_population   wf_countries.population%TYPE;
BEGIN
    find_area_pop(10, v_country_name, v_population);

    IF v_country_name IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Country Name : ' || v_country_name);
        DBMS_OUTPUT.PUT_LINE('Population   : ' || v_population);
    END IF;
END;

-- ========================================================================
-- 2c: Modifikasi find_area_pop (Tambah OUT p_density & variabel lokal v_area)
-- Alur:
-- 1. Tambah parameter ke-4: p_density OUT NUMBER (tanpa ukuran/presisi).
-- 2. Tambah variabel lokal v_area (di antara IS dan BEGIN) karena luas
--    wilayah hanya dipakai hitung internal dan tidak dikembalikan keluar.
-- 3. Di BEGIN: SELECT mengambil 3 kolom (country_name, population, area),
--    lalu menghitung kepadatan p_density := p_population / v_area.
-- 4. Di EXCEPTION: tambah ZERO_DIVIDE untuk jaga-jaga jika ada area = 0.
-- ========================================================================

CREATE OR REPLACE PROCEDURE find_area_pop (
    p_country_id   IN  wf_countries.country_id%TYPE,
    p_country_name OUT wf_countries.country_name%TYPE,
    p_population   OUT wf_countries.population%TYPE,
    p_density      OUT NUMBER
) IS
    v_area wf_countries.area%TYPE;
BEGIN
    SELECT country_name, population, area
    INTO p_country_name, p_population, v_area
    FROM wf_countries
    WHERE country_id = p_country_id;
    p_density := p_population / v_area;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Country with ID ' || p_country_id || ' does not exist.');
    WHEN ZERO_DIVIDE THEN
        DBMS_OUTPUT.PUT_LINE('Area is 0, population density cannot be calculated.');
END find_area_pop;

-- ========================================================================
-- 2d: Menguji find_area_pop Versi 4 Parameter (country_id = 2)
-- Alur:
-- 1. Tambah variabel penampung ke-3: v_density NUMBER.
-- 2. Panggil find_area_pop(2, ...) -> procedure menghitung 33098932 / 9984670
--    = 3.314975... dan menyimpannya ke v_density.
-- 3. Cetak Canada, 33098932, dan ROUND(v_density, 2) -> 3.31.
-- ========================================================================

DECLARE
    v_country_name wf_countries.country_name%TYPE;
    v_population   wf_countries.population%TYPE;
    v_density      NUMBER;
BEGIN
    find_area_pop(2, v_country_name, v_population, v_density);

    IF v_country_name IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Country Name       : ' || v_country_name);
        DBMS_OUTPUT.PUT_LINE('Population         : ' || v_population);
        DBMS_OUTPUT.PUT_LINE('Population Density : ' || ROUND(v_density, 2));
    END IF;
END;

-- ========================================================================
-- 3: Procedure square_num dengan Parameter IN OUT
-- Alur:
-- 1. Parameter p_num bermode IN OUT INTEGER: membawa nilai masuk, lalu
--    menimpa dirinya sendiri (p_num := p_num * p_num) dan mengirim hasilnya
--    kembali ke variabel pemanggil.
-- 2. Di blok uji, argumen aktual WAJIB berupa variabel (v_num), tidak boleh
--    literal langsung seperti square_num(4) karena mode IN OUT mengubah nilai.
-- 3. Hasil uji: 4 -> 16, 7 -> 49, dan -20 -> (-20)*(-20) = 400.
-- ========================================================================

-- Membuat procedure:
CREATE OR REPLACE PROCEDURE square_num (
    p_num IN OUT INTEGER
) IS
BEGIN
    p_num := p_num * p_num;
END square_num;

-- uji
DECLARE
    v_num INTEGER;
BEGIN
    v_num := 4;
    square_num(v_num);
    DBMS_OUTPUT.PUT_LINE('Square of 4   : ' || v_num);

    v_num := 7;
    square_num(v_num);
    DBMS_OUTPUT.PUT_LINE('Square of 7   : ' || v_num);

    v_num := -20;
    square_num(v_num);
    DBMS_OUTPUT.PUT_LINE('Square of -20 : ' || v_num);
END;

-- ========================================================================
-- 4 (4a): Memanggil find_area_pop dengan Named Notation (country_id = 2)
-- Alur:
-- 1. Setiap argumen dipasangkan dengan nama parameter formal memakai
--    operator asosiasi (=>), sehingga urutan bebas dibolak-balik dan kode
--    lebih mudah dibaca. Hasilnya tetap data Canada (33098932, 3.31).
-- 2. Query user_arguments di bawah dipakai di APEX untuk mengecek kembali
--    nama-nama parameter p_..., urutan posisi, tipe data, dan modenya dari
--    Data Dictionary jika lupa.
-- ========================================================================

DECLARE
    v_country_name wf_countries.country_name%TYPE;
    v_population   wf_countries.population%TYPE;
    v_density      NUMBER;
BEGIN
    find_area_pop(
        p_country_id   => 2,
        p_country_name => v_country_name,
        p_population   => v_population,
        p_density      => v_density
    );

    IF v_country_name IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Country Name       : ' || v_country_name);
        DBMS_OUTPUT.PUT_LINE('Population         : ' || v_population);
        DBMS_OUTPUT.PUT_LINE('Population Density : ' || ROUND(v_density, 2));
    END IF;
END;

-- Via Data Dictionary (SQL Commands):
SELECT argument_name, position, data_type, in_out
FROM user_arguments
WHERE object_name = 'FIND_AREA_POP'
ORDER BY position;

-- ========================================================================
-- 4b: Eksperimen Error (2 Named di depan, 2 Positional di belakang)
-- Alur:
-- 1. Dua parameter pertama pakai Named (=>), dua terakhir pakai Positional.
-- 2. Gagal saat kompilasi dengan error PLS-00306 ("a positional parameter
--    association may not follow a named association") karena di PL/SQL
--    parameter positional tidak boleh ditulis setelah parameter named.
-- ========================================================================
DECLARE
    v_country_name wf_countries.country_name%TYPE;
    v_population   wf_countries.population%TYPE;
    v_density      NUMBER;
BEGIN
    find_area_pop(
        p_country_id   => 2,
        p_country_name => v_country_name,
        v_population,
        v_density
    );

    IF v_country_name IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Country Name       : ' || v_country_name);
        DBMS_OUTPUT.PUT_LINE('Population         : ' || v_population);
        DBMS_OUTPUT.PUT_LINE('Population Density : ' || ROUND(v_density, 2));
    END IF;
END;

-- ========================================================================
-- 4c: Perbaikan Combination Notation (2 Positional di depan, 2 Named di belakang)
-- Alur:
-- 1. Dua parameter pertama ditulis positional (2, v_country_name), diikuti
--    dua parameter terakhir dengan named (=>).
-- 2. Memenuhi aturan combination notation -> lolos kompilasi dan berhasil
--    menampilkan data Canada (33098932, 3.31).
-- ========================================================================
DECLARE
    v_country_name wf_countries.country_name%TYPE;
    v_population   wf_countries.population%TYPE;
    v_density      NUMBER;
BEGIN
    find_area_pop(
        2,
        v_country_name,
        p_population => v_population,
        p_density    => v_density
    );

    IF v_country_name IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Country Name       : ' || v_country_name);
        DBMS_OUTPUT.PUT_LINE('Population         : ' || v_population);
        DBMS_OUTPUT.PUT_LINE('Population Density : ' || ROUND(v_density, 2));
    END IF;
END;

-- ========================================================================
-- 6: Nilai DEFAULT pada Parameter IN (Indonesia = 62)
-- Alur:
-- 1. SELECT mencari Indonesia di wf_countries pakai LIKE '%INDONESIA%'
--    (karena di tabel namanya 'Republic of Indonesia') -> dapat ID = 62.
-- 2. Modifikasi find_area_pop dengan menambahkan DEFAULT 62 pada
--    p_country_id IN (opsi DEFAULT hanya boleh untuk parameter IN).
-- 3. Di blok uji: karena p_country_id ada di posisi pertama, kita tidak
--    bisa sekadar menghapus angka 2 secara positional (akan error PLS-00306
--    karena v_country_name keliru masuk ke p_country_id). Solusinya panggil
--    memakai Named Notation untuk 3 parameter OUT saja. Procedure otomatis
--    memakai default 62 -> tampil Republic of Indonesia, 245452739, 127.88.
-- ========================================================================

-- Mencari country_id Indonesia di tabel wf_countries
SELECT country_id, country_name, population, area
FROM wf_countries
WHERE UPPER(country_name) LIKE '%INDONESIA%';

-- Modifikasi find_area_pop dengan DEFAULT 62 pada p_country_id
CREATE OR REPLACE PROCEDURE find_area_pop (
    p_country_id   IN  wf_countries.country_id%TYPE DEFAULT 62,
    p_country_name OUT wf_countries.country_name%TYPE,
    p_population   OUT wf_countries.population%TYPE,
    p_density      OUT NUMBER
) IS
    v_area wf_countries.area%TYPE;
BEGIN
    SELECT country_name, population, area
    INTO p_country_name, p_population, v_area
    FROM wf_countries
    WHERE country_id = p_country_id;

    p_density := p_population / v_area;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Country with ID ' || p_country_id || ' does not exist.');
    WHEN ZERO_DIVIDE THEN
        DBMS_OUTPUT.PUT_LINE('Area is 0, population density cannot be calculated.');
END find_area_pop;

-- Menguji anonymous block tanpa mengirim country_id & Perbaikannya
DECLARE
    v_country_name wf_countries.country_name%TYPE;
    v_population   wf_countries.population%TYPE;
    v_density      NUMBER;
BEGIN
    find_area_pop(
        p_country_name => v_country_name,
        p_population   => v_population,
        p_density      => v_density
    );

    IF v_country_name IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Country Name       : ' || v_country_name);
        DBMS_OUTPUT.PUT_LINE('Population         : ' || v_population);
        DBMS_OUTPUT.PUT_LINE('Population Density : ' || ROUND(v_density, 2));
    END IF;
END;
