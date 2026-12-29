DROP TABLE IF EXISTS staging;


CREATE TABLE staging
(
transaction_id	text,
transaction_date text,
branch_id text,
branch_name text,
branch_address text,
pharmacist_id text,
pharmacist_name text,
customer_id text,
customer_name text,
customer_phone text,
payment_method text,	
product_id text,
product_name text,	
category_name text,	
unit_price text,
quantity_sold text,
total_line_price text
);


--Updates
UPDATE staging
SET product_name = 'Panadol Extra 24 Tabs'
WHERE product_id = 'SKU-1001';

UPDATE staging
SET product_name = 'Concor 5mg 30 Tabs'
WHERE product_id = 'SKU-1007';

UPDATE staging
SET product_name = 'Glucophage 1000mg 30 Tabs'
WHERE product_id = 'SKU-1010';

UPDATE staging
SET product_name = 'Pampers Size 4 (52 pcs)'
WHERE product_id = 'SKU-1029';

UPDATE staging
SET branch_address = '12 El-Merghany St, Heliopolis, Cairo'
WHERE branch_id = 'BR-01';

UPDATE staging
SET pharmacist_name = 'Mohamed Saber'
WHERE pharmacist_id = 'PH-0102';

UPDATE staging
SET customer_phone = '+20' || RIGHT(REPLACE(customer_phone, ' ', ''), 10)
WHERE customer_phone <> '';

-- New branche
-------------------------------------------------------------------
-----------------------INSERT--------------------------------------
-------------------------------------------------------------------

BEGIN;

INSERT INTO branches (branch_code, branch_name, address)
SELECT DISTINCT branch_id, branch_name, branch_address
FROM staging ORDER BY branch_id;

INSERT INTO pharmacists (pharmacist_code, full_name, branch_id)
SELECT DISTINCT s.pharmacist_id, s.pharmacist_name, b.branch_id
FROM staging s
JOIN branches b ON b.branch_code = s.branch_id
ORDER BY s.pharmacist_id;

INSERT INTO branches (branch_code, branch_name, address)
VALUES ('BR-07', 'Dawaya New Capital',
        'Downtown Mall, R7, New Administrative Capital');

INSERT INTO pharmacists (pharmacist_code, full_name, branch_id)
SELECT 'PH-0113', 'Mai Hossam', branch_id
FROM branches WHERE branch_code = 'BR-07';

INSERT INTO categories (category_name)
SELECT DISTINCT category_name FROM staging ORDER BY category_name;

INSERT INTO products (sku, product_name, category_id, unit_price)
SELECT p.product_id, p.product_name, c.category_id,
       (SELECT s2.unit_price::numeric
        FROM staging s2
        WHERE s2.product_id = p.product_id
        GROUP BY s2.unit_price
        HAVING COUNT(*) > 1
        ORDER BY MIN(to_timestamp(s2.transaction_date, 'MM/DD/YYYY HH24:MI')) DESC
        LIMIT 1)
FROM (SELECT DISTINCT product_id, product_name, category_name FROM staging) p
JOIN categories c ON c.category_name = p.category_name
ORDER BY p.product_id;

INSERT INTO customers (customer_code, full_name, phone)
SELECT DISTINCT customer_id, customer_name, customer_phone
FROM staging
WHERE customer_id <> ''
ORDER BY customer_id;

COMMIT;


BEGIN;

INSERT INTO sales (transaction_code, sale_datetime, branch_id,
                   pharmacist_id, customer_id, payment_method)
SELECT DISTINCT st.transaction_id,
       to_timestamp(st.transaction_date, 'MM/DD/YYYY HH24:MI')::timestamp,
       b.branch_id, ph.pharmacist_id, cu.customer_id, st.payment_method
FROM staging st
JOIN branches b        ON b.branch_code = st.branch_id
JOIN pharmacists ph    ON ph.pharmacist_code = st.pharmacist_id
LEFT JOIN customers cu ON cu.customer_code = st.customer_id;

INSERT INTO sale_items (sale_id, product_id, quantity, unit_price)
SELECT DISTINCT s.sale_id, p.product_id,
       st.quantity_sold::int, st.unit_price::numeric
FROM staging st
JOIN sales s    ON s.transaction_code = st.transaction_id
JOIN products p ON p.sku = st.product_id;

COMMIT;
