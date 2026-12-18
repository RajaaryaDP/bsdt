# Panduan Lengkap Tahap 2: Membangun Aplikasi Global Fast Foods di Oracle APEX

> **Prasyarat:** File `fastfood_setup.sql` (Tahap 1) sudah dijalankan di **SQL Workshop → SQL Scripts** dengan `0 errors` dan semua objek PL/SQL berstatus `VALID`.
>
> **Tips Screenshot Laporan:** Di setiap poin bertanda **[SS]**, ambil screenshot layar APEX dan simpan berurutan (misal `01_setup.png`, `02_lov.png`, dst.) agar nanti tinggal dipasang ke file laporan Word.

---

## Peta Halaman Aplikasi

| Page | Nama Halaman | Tipe | Fitur / Objek Database |
|---|---|---|---|
| **1** | `Home` (Dashboard) | Cards + 2 Charts | KPI ringkasan + Chart **Function `calc_line_subtotal`** & penjualan per staff |
| **2** | `Price Audit Log` | Interactive Report | Tabel `F_PRICE_LOG` (hasil **Trigger `trg_audit_food_price`**) |
| **3–4** | `Food Items` & `Manage Food Item` | IR + Form (Drawer) | CRUD + LOV Kategori + Sequence `f_food_items_seq` + **Trigger Validasi & Audit** |
| **5–6** | `Customers` & `Manage Customer` | IR + Form (Drawer) | CRUD + Sequence `f_customers_seq` + **Function `get_customer_spending` & `get_customer_tier`** |
| **7–8** | `Orders` & `Order Details` | Master Detail (Drill Down) | CRUD Transaksi + LOV + Sequence `f_orders_seq` + **Compound Trigger `trg_order_lines_manage`** |
| **9** | `Sales Report` | Interactive Report (SQL) | JOIN 5 tabel + **Function `calc_line_subtotal`** |
| **10** | `Operational Tools` | Blank Page (2 Form + 1 IR) | **Procedure `assign_staff_shift`** & **Procedure `adjust_menu_price`** + Report Jadwal Shift |

*(Catatan: Jika nomor halaman di akun APEX-mu bergeser, cukup sesuaikan angka `P<nomor>_...` pada nama item di langkah-langkah di bawah.)*

---

## Bagian 2A — Buat Aplikasi, Shared LOV, dan Dashboard

### 1. Membuat Aplikasi Baru (`Page 1` & `Page 2`)
1. Dari halaman utama APEX, klik **App Builder** → klik **Create** → klik **New Application**.
2. Isi pengaturan aplikasi:
   - **Name:** `Global Fast Foods App`
   - **Appearance:** biarkan default (`Vita, Side Menu`). Klik ikon di sebelah kiri Name untuk mengganti ikon/warna (misal warna merah/biru dan ikon toko/keranjang) → klik **Save Icon**.
   - **Settings:** biarkan default (**Application ID** & **Schema** jangan diubah, **Authentication:** `Oracle APEX Accounts`).
3. Tambahkan halaman pertama di bagian **Pages**:
   - Klik **Add Page** → pilih **Interactive Report**.
   - **Page Name:** `Price Audit Log`
   - **Table or View:** klik ikon daftar, pilih `F_PRICE_LOG`
   - Klik **Set Icon** → pilih `fa-history` (atau ikon lain) → klik **Add Page**.
4. Scroll ke bawah → klik tombol **Create Application**.
5. **[SS]** Screenshot tampilan halaman utama `Global Fast Foods App` (terlihat Page `0`, `1`, `2`, `9999`).

---

### 2. Membuat 6 Shared LOV (Lists of Values)
Dari halaman utama aplikasi, klik **Shared Components** → di bagian **Other Components**, klik **Lists of Values**.

Ulangi langkah ini untuk **6 LOV** di bawah:
- Klik **Create** → pilih **From Scratch** → **Next**.
- Isi **Name** sesuai daftar, pilih **Type: Dynamic** → **Next**.
- **Data Source:** `Local Database`, **Source Type:** `SQL Query` → paste query → klik ikon centang validasi (✓) → **Next**.
- Pada **Column Mappings**, pastikan **Return Column = `R`** dan **Display Column = `D`** → klik **Create**.

1. **Name:** `LOV_REGULAR_MENUS`
   ```sql
   SELECT code || ' - ' || type AS d, code AS r
   FROM f_regular_menus
   ORDER BY code
   ```
2. **Name:** `LOV_PROMO_MENUS`
   ```sql
   SELECT code || ' - ' || name AS d, code AS r
   FROM f_promotional_menus
   ORDER BY code
   ```
3. **Name:** `LOV_CUSTOMERS`
   ```sql
   SELECT first_name || ' ' || last_name || ' (ID: ' || id || ')' AS d, id AS r
   FROM f_customers
   ORDER BY first_name, last_name
   ```
4. **Name:** `LOV_STAFFS`
   ```sql
   SELECT first_name || ' ' || last_name || ' (' || staff_type || ')' AS d, id AS r
   FROM f_staffs
   ORDER BY first_name, last_name
   ```
5. **Name:** `LOV_FOOD_ITEMS`
   ```sql
   SELECT description || ' ($' || TO_CHAR(price, 'FM99990.00') || ')' AS d, food_item_number AS r
   FROM f_food_items
   ORDER BY description
   ```
6. **Name:** `LOV_SHIFTS`
   ```sql
   SELECT code || ' - ' || description AS d, code AS r
   FROM f_shifts
   ORDER BY code
   ```

**[SS]** Screenshot daftar `Lists of Values` yang sudah memuat keenam LOV.

---

### 3. Membuat Dashboard di `Page 1 - Home`
Klik nomor `Application ...` di kiri atas untuk kembali ke home aplikasi → klik **`1 - Home`**.

#### A. Tambah Region KPI Cards (`Ringkasan Bisnis`)
1. Di panel bawah (tab **Regions**), drag **Cards** ke area **Body** (di atas `Page Navigation`).
   *(Opsional: region `Page Navigation` bawaan boleh diklik kanan → Delete jika ingin Home fokus ke Dashboard + menu samping).*
2. Di panel kanan (**Region**):
   - **Title:** `Ringkasan Bisnis`
   - **Source → Type:** `SQL Query`, paste:
     ```sql
     SELECT 'Total Orders' AS label,
            TO_CHAR(COUNT(*)) AS val,
            'fa-shopping-cart' AS icon
     FROM f_orders
     UNION ALL
     SELECT 'Total Pendapatan' AS label,
            '$' || TO_CHAR(NVL(SUM(order_total), 0), 'FM999,990.00') AS val,
            'fa-money' AS icon
     FROM f_orders
     UNION ALL
     SELECT 'Jumlah Menu' AS label,
            TO_CHAR(COUNT(*)) AS val,
            'fa-cutlery' AS icon
     FROM f_food_items
     UNION ALL
     SELECT 'Total Pelanggan' AS label,
            TO_CHAR(COUNT(*)) AS val,
            'fa-users' AS icon
     FROM f_customers
     ```
3. Klik tab **Attributes** (di atas panel kanan):
   - **Appearance → Layout:** `Grid`
   - **Grid Columns:** `4 Columns`
   - **Title → Column:** `VAL`
   - **Subtitle → Column:** `LABEL`
   - **Icon and Badge → Icon Source:** `Icon Class Column`
   - **Icon Column:** `ICON`

#### B. Tambah Chart 1 — Menu Terlaris (Bar Chart + Function `calc_line_subtotal`)
1. Drag region **Chart** ke **Body** (di bawah `Ringkasan Bisnis`).
2. Di panel kanan (**Region**): **Title:** `Menu Terlaris (Pendapatan)`.
3. Klik tab **Attributes** → **Chart → Type:** `Bar`.
4. Di panel kiri, expand `Menu Terlaris (Pendapatan)` → expand **Series** → klik **New**:
   - **Name:** `Pendapatan Menu`
   - **Source → Type:** `SQL Query`, paste:
     ```sql
     SELECT fi.description AS menu_name,
            SUM(calc_line_subtotal(ol.food_item_number, ol.quantity)) AS total_sales
     FROM f_order_lines ol
     JOIN f_food_items fi
       ON fi.food_item_number = ol.food_item_number
     GROUP BY fi.description
     ORDER BY total_sales DESC
     ```
   - **Column Mapping → Label:** `MENU_NAME`, **Value:** `TOTAL_SALES`.

#### C. Tambah Chart 2 — Penjualan per Staff (Pie Chart)
1. Drag region **Chart** ke sebelah kanan `Menu Terlaris (Pendapatan)` *(atau taruh di bawahnya lalu di panel kanan bagian **Layout → Start New Row** matikan/OFF supaya berdampingan 2 kolom)*.
2. **Title:** `Penjualan per Staff`.
3. Klik tab **Attributes** → **Chart → Type:** `Pie`.
4. Di panel kiri, expand `Penjualan per Staff` → expand **Series** → klik **New**:
   - **Name:** `Total Penjualan`
   - **Source → Type:** `SQL Query`, paste:
     ```sql
     SELECT s.first_name || ' ' || s.last_name AS staff_name,
            NVL(SUM(o.order_total), 0) AS total_revenue
     FROM f_staffs s
     JOIN f_orders o
       ON o.staff_id = s.id
     GROUP BY s.first_name, s.last_name
     ORDER BY total_revenue DESC
     ```
   - **Column Mapping → Label:** `STAFF_NAME`, **Value:** `TOTAL_REVENUE`.
5. Klik **Save** → klik tombol **Run** (▶) → login pakai akun APEX-mu.
6. **[SS]** Screenshot tampilan Dashboard (4 KPI Cards + 2 Chart).

---

## Bagian 2B — CRUD Food Items, Customers (Function), dan Master-Detail Orders

### 4. Halaman CRUD Menu (`Page 3 - Food Items` & `Page 4 - Manage Food Item`)

#### A. Buat Halaman lewat Page Wizard
1. Dari home aplikasi, klik **Create Page** → pilih **Interactive Report** → **Next**.
2. Isi properti:
   - **Page Number:** `3` (biarkan default)
   - **Name:** `Food Items`
   - **Page Mode:** `Normal`
   - **Include Form Page:** **ON**
   - **Form Page Number:** `4` (biarkan default)
   - **Form Page Name:** `Manage Food Item`
   - **Form Page Mode:** `Drawer`
   - **Data Source:** `Local Database`, **Source Type:** `Table`, **Table / View Name:** `F_FOOD_ITEMS`
   - **Use Breadcrumb:** ON, **Breadcrumb Parent Entry:** `Home (Page 1)`
   - **Use Navigation:** ON, **Navigation Preference:** `Create a new entry`, **Icon:** `fa-cutlery`
3. Klik **Next** → **Primary Key Column 1:** `FOOD_ITEM_NUMBER (Number)` → klik **Create Page**.

#### B. Pasang LOV & Auto-PK Sequence di `Page 4 - Manage Food Item`
1. Buka **`4 - Manage Food Item`** di Page Designer (bisa ganti angka di kotak switcher atas menjadi `4` lalu klik **Go**).
2. Di tab **Rendering** (kiri), pilih **`P4_REGULAR_CODE`**:
   - **Type:** `Popup LOV`
   - **Label:** `Regular Category`
   - Scroll ke **List of Values → Type:** `Shared Component`, **List of Values:** `LOV_REGULAR_MENUS`, **Display Null Value:** ON.
3. Pilih **`P4_PROMO_CODE`**:
   - **Type:** `Popup LOV`
   - **Label:** `Promotional Category`
   - **List of Values → Type:** `Shared Component`, **List of Values:** `LOV_PROMO_MENUS`, **Display Null Value:** ON.
4. Pindah ke tab **Processing** (ikon panah berputar di kiri atas Page Designer):
   - Klik kanan **Processes** → **Create Process**.
   - **Name:** `get_food_pk`, **Type:** `Execute Code`, **Language:** `PL/SQL`.
   - **PL/SQL Code:**
     ```sql
     BEGIN
         IF :P4_FOOD_ITEM_NUMBER IS NULL THEN
             SELECT f_food_items_seq.NEXTVAL
             INTO :P4_FOOD_ITEM_NUMBER
             FROM dual;
         END IF;
     END;
     ```
   - **PENTING:** Drag `get_food_pk` ke **atas** `Process form Manage Food Item`.
5. Klik **Save**.

*(Opsional biar nama kategori tampil di tabel Page 3: buka Page 3 → di `Columns`, klik `REGULAR_CODE` ubah Type ke `Plain Text (based on List of Values)` pilih `LOV_REGULAR_MENUS`; lakukan hal sama untuk `PROMO_CODE` dengan `LOV_PROMO_MENUS` → Save.)*

---

### 5. Halaman CRUD Pelanggan + Function (`Page 5 - Customers` & `Page 6 - Manage Customer`)

#### A. Buat Halaman lewat Page Wizard
1. Kembali ke home aplikasi → **Create Page** → pilih **Interactive Report** → **Next**.
2. Isi properti:
   - **Page Number:** `5`, **Name:** `Customers`, **Page Mode:** `Normal`
   - **Include Form Page:** **ON**, **Form Page Number:** `6`, **Form Page Name:** `Manage Customer`, **Form Page Mode:** `Drawer`
   - **Table / View Name:** `F_CUSTOMERS`
   - **Use Breadcrumb:** ON (`Home (Page 1)`), **Use Navigation:** ON (`Create a new entry`), **Icon:** `fa-users`
3. Klik **Next** → **Primary Key Column 1:** `ID (Number)` → klik **Create Page**.

#### B. Tampilkan Function `get_customer_spending` & `get_customer_tier` di `Page 5 - Customers`
1. Buka **`5 - Customers`** di Page Designer → klik region **`Customers`** di panel kiri.
2. Di panel kanan bagian **Source**:
   - Ubah **Type** dari `Table / View` menjadi **`SQL Query`**.
   - Paste query berikut:
     ```sql
     SELECT id,
            first_name,
            last_name,
            address,
            city,
            state,
            zip,
            phone_number,
            get_customer_spending(id) AS total_spending,
            get_customer_tier(id) AS customer_tier
     FROM f_customers
     ```
3. Klik **Save**. *(Link tombol Edit ke Page 6 tetap bekerja otomatis karena kolom `ID` tetap ada).*

#### C. Pasang Auto-PK Sequence di `Page 6 - Manage Customer`
1. Pindah ke **`6 - Manage Customer`** di Page Designer.
2. Buka tab **Processing** → klik kanan **Processes** → **Create Process**:
   - **Name:** `get_cust_pk`, **Type:** `Execute Code`, **Language:** `PL/SQL`.
   - **PL/SQL Code:**
     ```sql
     BEGIN
         IF :P6_ID IS NULL THEN
             SELECT f_customers_seq.NEXTVAL
             INTO :P6_ID
             FROM dual;
         END IF;
     END;
     ```
   - Drag `get_cust_pk` ke **atas** `Process form Manage Customer`.
3. Klik **Save**. *(Catatan: kolom `PHONE_NUMBER` di database bertipe `VARCHAR2(10)`, jadi saat tes tambah customer masukkan maksimal 10 digit angka, misal `0812345678`).*

---

### 6. Halaman Master-Detail Transaksi (`Page 7 - Orders` & `Page 8 - Order Details`)

#### A. Buat Halaman Master-Detail (Drill Down)
1. Kembali ke home aplikasi → **Create Page** → pilih **Master Detail** → **Next**.
2. Pilih Style: **Drill Down** → **Next**.
3. **Master Page Definition:**
   - **Page Number:** `7`, **Name:** `Orders`
   - **Table / View Name:** `F_ORDERS`
   - **Use Breadcrumb:** ON (`Home (Page 1)`), **Use Navigation:** ON (`Create a new entry`), **Icon:** `fa-shopping-cart` → **Next**.
4. **Master Primary Key:**
   - **Primary Key Column 1:** `ORDER_NUMBER (Number)`
   - **Form Navigation Order:** `ORDER_NUMBER (Number)` → **Next**.
5. **Detail Page Definition:**
   - **Page Number:** `8`, **Name:** `Order Details`
   - **Table / View Name:** `F_ORDER_LINES` → **Next**.
6. **Detail Primary Key & Relationship:**
   - **Primary Key Column 1:** `ORDER_NUMBER (Number)`
   - **Primary Key Column 2:** `FOOD_ITEM_NUMBER (Number)`
   - **Master Detail Foreign Key:** `ORDER_NUMBER -> ORDER_NUMBER`
   - Klik **Create Page**.

#### B. Konfigurasi `Page 8 - Order Details` (LOV, Query Only `ORDER_TOTAL`, Editable Detail Grid, & Sequence)
Buka **`8 - Order Details`** di Page Designer:

1. **Atur Item di Region Master (`Form on F_ORDERS`):**
   - Pilih **`P8_CUST_ID`** → Type: `Popup LOV`, Label: `Customer`, LOV Type: `Shared Component` → `LOV_CUSTOMERS`.
   - Pilih **`P8_STAFF_ID`** → Type: `Popup LOV`, Label: `Staff`, LOV Type: `Shared Component` → `LOV_STAFFS`.
   - Pilih **`P8_ORDER_DATE`** → Scroll ke **Default** → Type: `Expression`, Language: `PL/SQL`, PL/SQL Expression: `SYSDATE`.
   - **PENTING — Pilih `P8_ORDER_TOTAL`:**
     - **Identification → Type:** `Display Only`
     - **Label:** `Order Total (Otomatis)`
     - **Source → Query Only:** **ON** *(wajib ON supaya nilai hasil hitungan otomatis Compound Trigger tidak tertimpa saat form di-submit!)*.

2. **Atur Kolom di Region Detail (`Order Details` — tetap biarkan `Interactive Grid` agar bisa tambah/ubah/hapus item!):**
   - Di panel kiri, expand region **`Order Details`** → expand **Columns**:
   - Klik **`FOOD_ITEM_NUMBER`**:
     - **Type:** `Popup LOV`
     - **Heading:** `Menu Item`
     - **List of Values → Type:** `Shared Component`, **List of Values:** `LOV_FOOD_ITEMS`
     - Pastikan **Source → Query Only:** **OFF** (agar bisa dipilih saat klik *Add Row*).
   - Klik **`QUANTITY`**:
     - **Type:** `Number Field`, **Heading:** `Quantity`.
   - Klik **`ORDER_NUMBER`**: biarkan `Hidden` (sudah otomatis terisi `P8_ORDER_NUMBER` oleh wizard).

3. **Tambah Auto-PK Sequence untuk Order Baru:**
   - Buka tab **Processing** → klik kanan **Processes** → **Create Process**:
     - **Name:** `get_order_pk`, **Type:** `Execute Code`, **Language:** `PL/SQL`.
     - **PL/SQL Code:**
       ```sql
       BEGIN
           IF :P8_ORDER_NUMBER IS NULL THEN
               SELECT f_orders_seq.NEXTVAL
               INTO :P8_ORDER_NUMBER
               FROM dual;
           END IF;
       END;
       ```
   - Drag `get_order_pk` ke **atas** `Process form Form on F_ORDERS`.
   - **JANGAN hapus** proses `Order Details - Save Interactive Grid Data` (karena grid item pesanan memang dipakai untuk input/edit/hapus baris pesanan).
4. Klik **Save**.

*(Opsional di Page 7 `Orders`: ubah kolom `CUST_ID` dan `STAFF_ID` ke `Plain Text (based on List of Values)` memakai `LOV_CUSTOMERS` dan `LOV_STAFFS` agar tabel Orders menampilkan nama pelanggan & staff, bukan angka ID).*

---

## Bagian 2C — Sales Report, Halaman Procedure, dan Rapikan Navigasi

### 7. Halaman `Page 9 - Sales Report` (JOIN 5 Tabel + Function `calc_line_subtotal`)
1. Kembali ke home aplikasi → **Create Page** → pilih **Interactive Report** → **Next**.
2. Isi properti:
   - **Page Number:** `9`, **Name:** `Sales Report`, **Page Mode:** `Normal`
   - **Include Form Page:** **OFF**
   - **Data Source:** `Local Database`, **Source Type:** **`SQL Query`**, paste:
     ```sql
     SELECT o.order_number,
            o.order_date,
            c.first_name || ' ' || c.last_name AS customer_name,
            s.first_name || ' ' || s.last_name AS staff_name,
            fi.description AS menu_item,
            fi.price AS unit_price,
            ol.quantity,
            calc_line_subtotal(ol.food_item_number, ol.quantity) AS line_subtotal,
            o.order_total
     FROM f_orders o
     JOIN f_customers c
       ON c.id = o.cust_id
     JOIN f_staffs s
       ON s.id = o.staff_id
     JOIN f_order_lines ol
       ON ol.order_number = o.order_number
     JOIN f_food_items fi
       ON fi.food_item_number = ol.food_item_number
     ORDER BY o.order_date DESC, o.order_number DESC
     ```
   - **Use Breadcrumb:** ON (`Home (Page 1)`), **Use Navigation:** ON (`Create a new entry`), **Icon:** `fa-file-text-o`.
3. Klik **Create Page** → **Save**.

---

### 8. Halaman `Page 10 - Operational Tools` (Menjalankan 2 Stored Procedure)
1. Kembali ke home aplikasi → **Create Page** → pilih **Blank Page** → **Next**.
2. Isi properti:
   - **Page Number:** `10`, **Name:** `Operational Tools`, **Page Mode:** `Normal`
   - **Use Breadcrumb:** ON (`Home (Page 1)`), **Use Navigation:** ON (`Create a new entry`), **Icon:** `fa-cogs`
3. Klik **Create Page** → langsung terbuka di Page Designer.

#### A. Region 1 — Form `Assign Staff Shift` (Procedure `assign_staff_shift`)
1. Dari tab **Regions** (bawah), drag **Static Content** ke **Body** → **Title:** `Assign Staff Shift`.
2. Dari tab **Items** (bawah), drag 3 item berikut ke **Region Body** milik `Assign Staff Shift`:
   - **`P10_SHIFT_CODE`**: Type `Select List`, Label `Shift`, LOV Type `Shared Component` → `LOV_SHIFTS`, Display Null Value: ON (`- Pilih Shift -`).
   - **`P10_STAFF_ID`**: Type `Select List`, Label `Staff`, LOV Type `Shared Component` → `LOV_STAFFS`, Display Null Value: ON (`- Pilih Staff -`).
   - **`P10_ASSIGN_DATE`**: Type `Date Picker`, Label `Tanggal Shift`, **Appearance → Format Mask:** `YYYY-MM-DD`.
3. Dari tab **Buttons** (bawah), drag **Button** ke posisi `NEXT` / `CREATE` pada region `Assign Staff Shift`:
   - **Button Name:** `BTN_ASSIGN_SHIFT`, **Label:** `Assign Shift`, **Appearance → Hot:** ON, **Behavior → Action:** `Submit Page`.
4. Pindah ke tab **Processing** → klik kanan **Processes** → **Create Process**:
   - **Name:** `Run Assign Staff Shift`, **Type:** `Execute Code`, **Language:** `PL/SQL`.
   - **PL/SQL Code:**
     ```sql
     BEGIN
         assign_staff_shift(
             p_shift_code  => :P10_SHIFT_CODE,
             p_staff_id    => :P10_STAFF_ID,
             p_assign_date => CASE
                                  WHEN :P10_ASSIGN_DATE IS NOT NULL
                                  THEN TO_DATE(SUBSTR(:P10_ASSIGN_DATE, 1, 10), 'YYYY-MM-DD')
                                  ELSE TRUNC(SYSDATE)
                              END
         );
     END;
     ```
   - **Success Message:** `Jadwal shift staff berhasil ditambahkan.`
   - **Server-side Condition → When Button Pressed:** **`BTN_ASSIGN_SHIFT`** *(wajib diisi!)*.

#### B. Region 2 — Form `Adjust Menu Price` (Procedure `adjust_menu_price`)
1. Kembali ke tab **Rendering**, drag **Static Content** ke sebelah kanan `Assign Staff Shift` *(atau taruh di bawahnya lalu **Layout → Start New Row:** OFF)* → **Title:** `Adjust Menu Price`.
2. Drag 2 item ke **Region Body** milik `Adjust Menu Price`:
   - **`P10_REGULAR_CODE`**: Type `Select List`, Label `Kategori Menu Reguler`, LOV Type `Shared Component` → `LOV_REGULAR_MENUS`, Display Null Value: ON (`- Pilih Kategori -`).
   - **`P10_PERCENT`**: Type `Number Field`, Label `Persentase Perubahan (%)`.
3. Drag **Button** ke posisi `NEXT` / `CREATE` pada region `Adjust Menu Price`:
   - **Button Name:** `BTN_ADJUST_PRICE`, **Label:** `Update Harga Kategori`, **Appearance → Hot:** ON, **Behavior → Action:** `Submit Page`.
4. Pindah ke tab **Processing** → klik kanan **Processes** → **Create Process**:
   - **Name:** `Run Adjust Menu Price`, **Type:** `Execute Code`, **Language:** `PL/SQL`.
   - **PL/SQL Code:**
     ```sql
     BEGIN
         adjust_menu_price(
             p_regular_code => :P10_REGULAR_CODE,
             p_percent      => :P10_PERCENT
         );
     END;
     ```
   - **Success Message:** `Harga menu berhasil diubah dan tercatat otomatis di Price Audit Log.`
   - **Server-side Condition → When Button Pressed:** **`BTN_ADJUST_PRICE`** *(wajib diisi!)*.

#### C. Region 3 — Report `Daftar Jadwal Shift Staff`
1. Kembali ke tab **Rendering**, drag **Interactive Report** ke **Body** (di bawah kedua form, pastikan **Layout → Start New Row:** ON).
2. **Title:** `Daftar Jadwal Shift Staff`.
3. **Source → Type:** `SQL Query`, paste:
   ```sql
   SELECT sa.shift_assign_date AS tanggal_shift,
          sh.code AS shift_code,
          sh.description AS jam_shift,
          st.id AS staff_id,
          st.first_name || ' ' || st.last_name AS staff_name,
          st.staff_type
   FROM f_shift_assignments sa
   JOIN f_shifts sh
     ON sh.code = sa.code
   JOIN f_staffs st
     ON st.id = sa.id
   ORDER BY sa.shift_assign_date DESC, sh.code
   ```
4. Klik **Save**.

---

### 9. Merapikan Urutan & Ikon Menu Navigasi
1. Kembali ke home aplikasi → **Shared Components** → **Navigation and Search → Navigation Menu** → klik **`Navigation Menu`**.
2. Edit **Sequence** dan **Image/Class** agar urutan menu rapi dari atas ke bawah:
   - `10` — `Home` (`fa-home`)
   - `20` — `Food Items` (`fa-cutlery`)
   - `30` — `Customers` (`fa-users`)
   - `40` — `Orders` (`fa-shopping-cart`)
   - `50` — `Sales Report` (`fa-file-text-o`)
   - `60` — `Operational Tools` (`fa-cogs`)
   - `70` — `Price Audit Log` (`fa-history`)
3. Klik **Apply Changes** pada tiap entri yang diubah.

---

## Bagian 2D — Checklist Pengujian & Screenshot (Sekalian untuk Demo Video & Laporan)

Jalankan aplikasi (**Run Application**) lalu lakukan 7 skenario pengujian berikut sambil ambil screenshot **[SS]**:

1. **Dashboard (`Home`):**
   - **[SS]** Pastikan 4 KPI Cards, Bar Chart *Menu Terlaris*, dan Pie Chart *Penjualan per Staff* tampil normal.
2. **CRUD Menu + Trigger Validasi (`Food Items`):**
   - Klik **Create** → coba isi `Description: Test Error`, `Price: -5`, pilih kategori → klik **Create** → **[SS]** error dari trigger `trg_validate_food_item` (*"Harga menu harus lebih besar dari 0"*).
   - Ubah `Price` menjadi `3.50` → klik **Create** → berhasil tersimpan dengan ID otomatis dari `f_food_items_seq`. **[SS]**
3. **Trigger Audit Harga (`Food Items` → `Price Audit Log`):**
   - Klik Edit pada salah satu menu → ubah harganya (misal tambah `0.50`) → **Save**.
   - Buka menu **`Price Audit Log`** → **[SS]** baris perubahan harga baru langsung muncul otomatis (memuat harga lama, harga baru, user APEX, dan tanggal).
4. **CRUD Customer + Function Spending & Tier (`Customers`):**
   - **[SS]** Halaman `Customers` menampilkan kolom `Total Spending` dan `Customer Tier` (`Gold`, `Silver`, `Bronze`).
   - Klik **Create** → tambah 1 pelanggan baru (nomor HP maks 10 digit) → cek tier otomatis `'New'`. **[SS]**
5. **Master-Detail Order + Compound Trigger (`Orders` → `Order Details`):**
   - Di **`Orders`**, klik **Create** → pilih Customer, Staff, tanggal → klik **Create** (terbuat order baru dengan nomor dari `f_orders_seq`).
   - Buka kembali order baru tersebut (klik ikon Edit) → di tabel **`Order Details`** bawah, klik **Add Row** → pilih Menu, coba isi `Quantity = 0` → klik **Save** → **[SS]** error dari Compound Trigger (*"Jumlah pesanan harus lebih besar dari 0"*).
   - Ubah `Quantity` menjadi `2` → klik **Save** → refresh halaman (F5) atau kembali ke **`Orders`** → **[SS]** `Order Total` langsung terhitung otomatis sesuai `price × quantity`.
6. **Sales Report + Function (`Sales Report`):**
   - Buka **`Sales Report`** → **[SS]** tabel gabungan 5 tabel dengan kolom `Line Subtotal` hasil function `calc_line_subtotal` (coba juga fitur Search / Filter bawaan Interactive Report).
7. **Stored Procedures (`Operational Tools`):**
   - **Tes `assign_staff_shift`:** pilih Shift `2`, Staff `Andi Pratama`, pilih tanggal → klik **Assign Shift** → **[SS]** muncul pesan sukses dan baris baru langsung tampil di `Daftar Jadwal Shift Staff`. *(Coba klik sekali lagi dengan Shift & Staff yang sama → **[SS]** muncul pesan error duplikat dari exception `DUP_VAL_ON_INDEX`!).*
   - **Tes `adjust_menu_price`:** pilih Kategori `10 - Breakfast`, isi Persentase `10` → klik **Update Harga Kategori** → **[SS]** pesan sukses, lalu buka **`Price Audit Log`** → **[SS]** log perubahan harga massal otomatis masuk!
