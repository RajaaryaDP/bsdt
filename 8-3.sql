-- 2a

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

--2b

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

--2c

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


-- 2d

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

--3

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

--4 Memanggil find_area_pop dengan Named Notation (country_id = 2)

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

--4b Dua parameter pertama Named, dua parameter terakhir Positional (menguji error)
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

--4c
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

--6
--Mencari country_id Indonesia di tabel wf_countries
SELECT country_id, country_name, population, area
FROM wf_countries
WHERE UPPER(country_name) LIKE '%INDONESIA%';

--Modifikasi find_area_pop dengan DEFAULT 62 pada p_country_id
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

--Menguji anonymous block tanpa mengirim country_id & Perbaikannya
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






