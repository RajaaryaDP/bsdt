-- ============================================================================
-- TAHAP 1: Setup Database Global Fast Foods (Oracle APEX - SQL Scripts)
-- Upload file ini di: SQL Workshop -> SQL Scripts -> Upload -> Run
-- ============================================================================

-- 1. Tabel Audit Log Perubahan Harga Menu (untuk Trigger Audit)
CREATE TABLE f_price_log (
    log_id           NUMBER(8,0) CONSTRAINT f_plog_pk PRIMARY KEY,
    food_item_number NUMBER(5,0) NOT NULL,
    description      VARCHAR2(100),
    old_price        NUMBER(8,2),
    new_price        NUMBER(8,2),
    changed_by       VARCHAR2(50),
    changed_date     DATE
);

-- 2. Sequences (Auto-generate Primary Key di APEX)
CREATE SEQUENCE f_customers_seq
    START WITH 500
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE f_food_items_seq
    START WITH 100
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE f_orders_seq
    START WITH 5690
    INCREMENT BY 1
    MAXVALUE 99999
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE f_staffs_seq
    START WITH 30
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE f_price_log_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- 3. Stored Functions
-- 3a. Hitung subtotal per baris item order
CREATE OR REPLACE FUNCTION calc_line_subtotal (
    p_food_item_number IN f_food_items.food_item_number%TYPE,
    p_quantity         IN f_order_lines.quantity%TYPE
) RETURN NUMBER IS
    v_price f_food_items.price%TYPE;
BEGIN
    SELECT price
    INTO v_price
    FROM f_food_items
    WHERE food_item_number = p_food_item_number;

    RETURN ROUND(v_price * p_quantity, 2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END calc_line_subtotal;
/

-- 3b. Hitung total belanja pelanggan
CREATE OR REPLACE FUNCTION get_customer_spending (
    p_cust_id IN f_customers.id%TYPE
) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(order_total), 0)
    INTO v_total
    FROM f_orders
    WHERE cust_id = p_cust_id;

    RETURN ROUND(v_total, 2);
END get_customer_spending;
/

-- 3c. Tentukan tier membership pelanggan berdasarkan total belanja
CREATE OR REPLACE FUNCTION get_customer_tier (
    p_cust_id IN f_customers.id%TYPE
) RETURN VARCHAR2 IS
    v_spending NUMBER;
BEGIN
    v_spending := get_customer_spending(p_cust_id);

    IF v_spending >= 100 THEN
        RETURN 'Gold';
    ELSIF v_spending >= 30 THEN
        RETURN 'Silver';
    ELSIF v_spending > 0 THEN
        RETURN 'Bronze';
    ELSE
        RETURN 'New';
    END IF;
END get_customer_tier;
/

-- 4. Stored Procedures
-- 4a. Penjadwalan shift staff (dipanggil dari halaman APEX)
CREATE OR REPLACE PROCEDURE assign_staff_shift (
    p_shift_code  IN f_shifts.code%TYPE,
    p_staff_id    IN f_staffs.id%TYPE,
    p_assign_date IN DATE DEFAULT SYSDATE
) IS
    v_dummy NUMBER;
BEGIN
    BEGIN
        SELECT 1 INTO v_dummy FROM f_shifts WHERE code = p_shift_code;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20010, 'Kode shift tidak ditemukan.');
    END;

    BEGIN
        SELECT 1 INTO v_dummy FROM f_staffs WHERE id = p_staff_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20011, 'ID staff tidak ditemukan.');
    END;

    INSERT INTO f_shift_assignments (code, id, shift_assign_date)
    VALUES (p_shift_code, p_staff_id, NVL(p_assign_date, TRUNC(SYSDATE)));
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20012, 'Staff tersebut sudah terjadwal pada shift ini.');
END assign_staff_shift;
/

-- 4b. Penyesuaian harga massal per kategori menu reguler (memicu Trigger Audit)
CREATE OR REPLACE PROCEDURE adjust_menu_price (
    p_regular_code IN f_regular_menus.code%TYPE,
    p_percent      IN NUMBER
) IS
BEGIN
    IF p_percent IS NULL OR p_percent = 0 OR p_percent < -50 OR p_percent > 100 THEN
        RAISE_APPLICATION_ERROR(-20013, 'Persentase harus antara -50 sampai 100 dan tidak boleh 0.');
    END IF;

    UPDATE f_food_items
    SET price = ROUND(price * (1 + p_percent / 100), 2)
    WHERE regular_code = p_regular_code;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20014, 'Tidak ada menu ditemukan untuk kategori reguler tersebut.');
    END IF;
END adjust_menu_price;
/

-- 5. Triggers
-- 5a. Validasi harga dan kategori menu sebelum INSERT/UPDATE
CREATE OR REPLACE TRIGGER trg_validate_food_item
BEFORE INSERT OR UPDATE ON f_food_items
FOR EACH ROW
BEGIN
    IF :NEW.price IS NULL OR :NEW.price <= 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Harga menu harus lebih besar dari 0.');
    END IF;

    IF :NEW.regular_code IS NULL AND :NEW.promo_code IS NULL THEN
        RAISE_APPLICATION_ERROR(-20002, 'Menu harus memiliki kategori Regular atau Promotional.');
    END IF;
END trg_validate_food_item;
/

-- 5b. Audit otomatis setiap perubahan harga menu
CREATE OR REPLACE TRIGGER trg_audit_food_price
AFTER UPDATE OF price ON f_food_items
FOR EACH ROW
WHEN (NEW.price <> OLD.price)
BEGIN
    INSERT INTO f_price_log (
        log_id, food_item_number, description,
        old_price, new_price, changed_by, changed_date
    ) VALUES (
        f_price_log_seq.NEXTVAL,
        :OLD.food_item_number,
        :NEW.description,
        :OLD.price,
        :NEW.price,
        NVL(SYS_CONTEXT('APEX$SESSION', 'APP_USER'), USER),
        SYSDATE
    );
END trg_audit_food_price;
/

-- 5c. Compound Trigger: validasi quantity + auto-update ORDER_TOTAL di F_ORDERS
CREATE OR REPLACE TRIGGER trg_order_lines_manage
FOR INSERT OR UPDATE OR DELETE ON f_order_lines
COMPOUND TRIGGER
    TYPE t_order_map IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;
    g_orders t_order_map;

    BEFORE EACH ROW IS
    BEGIN
        IF INSERTING OR UPDATING THEN
            IF :NEW.quantity IS NULL OR :NEW.quantity <= 0 THEN
                RAISE_APPLICATION_ERROR(-20003, 'Jumlah pesanan (quantity) harus lebih besar dari 0.');
            END IF;
        END IF;
    END BEFORE EACH ROW;

    AFTER EACH ROW IS
    BEGIN
        IF INSERTING OR UPDATING THEN
            g_orders(:NEW.order_number) := TRUE;
        END IF;
        IF DELETING OR UPDATING THEN
            g_orders(:OLD.order_number) := TRUE;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_order_num PLS_INTEGER;
    BEGIN
        v_order_num := g_orders.FIRST;
        WHILE v_order_num IS NOT NULL LOOP
            UPDATE f_orders o
            SET o.order_total = (
                SELECT NVL(SUM(ol.quantity * fi.price), 0)
                FROM f_order_lines ol
                JOIN f_food_items fi
                  ON fi.food_item_number = ol.food_item_number
                WHERE ol.order_number = v_order_num
            )
            WHERE o.order_number = v_order_num;

            v_order_num := g_orders.NEXT(v_order_num);
        END LOOP;
        g_orders.DELETE;
    END AFTER STATEMENT;
END trg_order_lines_manage;
/

-- 6. Tambahan Data Dummy (agar Report & Dashboard lebih lengkap)
INSERT INTO f_regular_menus (code, type, hours_served)
VALUES ('30', 'Beverages', 'All Day');

INSERT INTO f_promotional_menus (code, name, start_date, end_date, give_away)
VALUES ('120', 'Combo Hemat', TO_DATE('2026-01-01', 'YYYY-MM-DD'), TO_DATE('2026-12-31', 'YYYY-MM-DD'), 'free iced tea');

INSERT INTO f_food_items (food_item_number, description, price, regular_code, promo_code)
VALUES (94, 'Classic Cheese Burger', 4.99, '20', NULL);
INSERT INTO f_food_items (food_item_number, description, price, regular_code, promo_code)
VALUES (95, 'Crispy Chicken Sandwich', 5.49, '20', NULL);
INSERT INTO f_food_items (food_item_number, description, price, regular_code, promo_code)
VALUES (96, 'Pancake Breakfast Combo', 4.25, '10', NULL);
INSERT INTO f_food_items (food_item_number, description, price, regular_code, promo_code)
VALUES (97, 'Chicken Nuggets (6 pcs)', 3.99, '20', '100');
INSERT INTO f_food_items (food_item_number, description, price, regular_code, promo_code)
VALUES (98, 'Iced Lemon Tea', 1.75, '30', NULL);
INSERT INTO f_food_items (food_item_number, description, price, regular_code, promo_code)
VALUES (99, 'Double Beef Burger Meal', 7.50, NULL, '120');

INSERT INTO f_customers (id, first_name, last_name, address, city, state, zip, phone_number)
VALUES (457, 'Budi', 'Santoso', 'Jl. Merdeka No. 10', 'Malang', 'East Java', 65111, '0812345678');
INSERT INTO f_customers (id, first_name, last_name, address, city, state, zip, phone_number)
VALUES (458, 'Siti', 'Rahmawati', 'Jl. Soekarno Hatta 25', 'Malang', 'East Java', 65141, '0813456789');
INSERT INTO f_customers (id, first_name, last_name, address, city, state, zip, phone_number)
VALUES (459, 'Dimas', 'Saputra', 'Jl. Veteran No. 8', 'Surabaya', 'East Java', 60175, '0856789012');
INSERT INTO f_customers (id, first_name, last_name, address, city, state, zip, phone_number)
VALUES (460, 'Nadia', 'Putri', 'Jl. Ijen No. 15', 'Malang', 'East Java', 65112, '0821987654');

INSERT INTO f_staffs (id, first_name, last_name, birthdate, salary, overtime_rate, training, staff_type, manager_id, manager_budget, manager_target)
VALUES (21, 'Andi', 'Pratama', TO_DATE('1999-05-14', 'YYYY-MM-DD'), 8.50, 12.50, 'POS System', 'Order Taker', 19, NULL, NULL);
INSERT INTO f_staffs (id, first_name, last_name, birthdate, salary, overtime_rate, training, staff_type, manager_id, manager_budget, manager_target)
VALUES (22, 'Rina', 'Wijaya', TO_DATE('1998-11-20', 'YYYY-MM-DD'), 9.25, 13.50, 'POS System', 'Order Taker', 19, NULL, NULL);

INSERT INTO f_shifts (code, description)
VALUES (3, '12pm to 6pm');

INSERT INTO f_shift_assignments (code, id, shift_assign_date)
VALUES (2, 9, TO_DATE('2026-12-10', 'YYYY-MM-DD'));
INSERT INTO f_shift_assignments (code, id, shift_assign_date)
VALUES (1, 21, TO_DATE('2026-12-11', 'YYYY-MM-DD'));
INSERT INTO f_shift_assignments (code, id, shift_assign_date)
VALUES (3, 22, TO_DATE('2026-12-11', 'YYYY-MM-DD'));

-- Tes trigger audit harga (Fries 1.09 -> 1.19)
UPDATE f_food_items
SET price = 1.19
WHERE food_item_number = 90;

-- Tambahan transaksi order (ORDER_TOTAL otomatis diisi oleh trg_order_lines_manage)
INSERT INTO f_orders (order_number, order_date, order_total, cust_id, staff_id)
VALUES (5679, TO_DATE('2026-12-10', 'YYYY-MM-DD'), 0, 457, 12);
INSERT INTO f_orders (order_number, order_date, order_total, cust_id, staff_id)
VALUES (5680, TO_DATE('2026-12-11', 'YYYY-MM-DD'), 0, 458, 21);
INSERT INTO f_orders (order_number, order_date, order_total, cust_id, staff_id)
VALUES (5681, TO_DATE('2026-12-12', 'YYYY-MM-DD'), 0, 459, 22);
INSERT INTO f_orders (order_number, order_date, order_total, cust_id, staff_id)
VALUES (5682, TO_DATE('2026-12-13', 'YYYY-MM-DD'), 0, 460, 12);
INSERT INTO f_orders (order_number, order_date, order_total, cust_id, staff_id)
VALUES (5683, TO_DATE('2026-12-14', 'YYYY-MM-DD'), 0, 457, 21);
INSERT INTO f_orders (order_number, order_date, order_total, cust_id, staff_id)
VALUES (5684, TO_DATE('2026-12-15', 'YYYY-MM-DD'), 0, 456, 22);
INSERT INTO f_orders (order_number, order_date, order_total, cust_id, staff_id)
VALUES (5685, TO_DATE('2026-12-16', 'YYYY-MM-DD'), 0, 458, 21);
INSERT INTO f_orders (order_number, order_date, order_total, cust_id, staff_id)
VALUES (5686, TO_DATE('2026-12-17', 'YYYY-MM-DD'), 0, 123, 12);

INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5679, 94, 3);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5679, 98, 3);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5679, 90, 2);

INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5680, 99, 4);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5680, 93, 2);

INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5681, 95, 2);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5681, 97, 2);

INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5682, 96, 3);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5682, 98, 2);

INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5683, 99, 2);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5683, 94, 2);

INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5684, 95, 3);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5684, 90, 3);

INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5685, 97, 4);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5685, 93, 2);

INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5686, 99, 3);
INSERT INTO f_order_lines (order_number, food_item_number, quantity) VALUES (5686, 96, 2);

COMMIT;

-- 7. Verifikasi objek PL/SQL dan hasil trigger
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'CALC_LINE_SUBTOTAL', 'GET_CUSTOMER_SPENDING', 'GET_CUSTOMER_TIER',
    'ASSIGN_STAFF_SHIFT', 'ADJUST_MENU_PRICE',
    'TRG_VALIDATE_FOOD_ITEM', 'TRG_AUDIT_FOOD_PRICE', 'TRG_ORDER_LINES_MANAGE'
)
ORDER BY object_type, object_name;

SELECT order_number, order_date, order_total, cust_id, staff_id
FROM f_orders
ORDER BY order_number;

SELECT * FROM f_price_log;
