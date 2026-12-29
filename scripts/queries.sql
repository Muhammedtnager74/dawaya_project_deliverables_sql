-- Q1 : Products that cost more than 300
SELECT p.product_name , c.category_name, p.unit_price
FROM products p
INNER JOIN categories c
ON c.category_id = p.category_id
WHERE p.unit_price > 300
ORDER BY p.unit_price DESC;

--Q2 : New Egyptian bills in August
SELECT s.transaction_code, s.sale_datetime,
       ph.full_name AS pharmacist, s.payment_method
FROM sales s
JOIN branches b     ON b.branch_id = s.branch_id
JOIN pharmacists ph ON ph.pharmacist_id = s.pharmacist_id
WHERE b.branch_name = 'Dawaya Heliopolis'
  AND s.sale_datetime >= '2026-08-01'
  AND s.sale_datetime <  '2026-09-01'
ORDER BY s.sale_datetime DESC;

--Q3 : The guests who paid in cash in Nasr City or Dokki
SELECT s.transaction_code, s.sale_datetime, b.branch_name
FROM sales s
JOIN branches b ON b.branch_id = s.branch_id
WHERE s.customer_id IS NULL
  AND s.payment_method = 'Cash'
  AND (b.branch_name = 'Dawaya Nasr City'
       OR b.branch_name = 'Dawaya Dokki')
ORDER BY s.sale_datetime;

-- Q4 :For each branch, show the total revenue and the number of transactions.
--    Show only branches with more than 35 transactions, highest revenue first.
SELECT b.branch_name,
       SUM(si.quantity * si.unit_price) AS total_revenue,
	   COUNT(DISTINCT s.sale_id) AS num_transactions	   
FROM branches b
JOIN sales s
ON b.branch_id = s.branch_id
JOIN sale_items si 
ON si.sale_id = s.sale_id
GROUP BY b.branch_name
HAVING COUNT(DISTINCT s.sale_id) > 35
ORDER BY total_revenue DESC;


-- Q5 :For each product category, show the total quantity sold and the average unit price.
--     Show only categories with more than 90 units sold.
SELECT c.category_name , SUM(si.quantity) AS units_sold , ROUND(AVG(si.unit_price), 2) AS avg_unit_price
FROM products p
JOIN categories c
ON c.category_id = p.category_id
JOIN sale_items si
ON si.product_id = p.product_id
GROUP BY c.category_name
HAVING SUM(si.quantity)>90
ORDER BY units_sold DESC;

-- Q6 :For each pharmacist, show the total revenue they handled and their average transaction value.
--     Show only pharmacists above EGP 15,000.
SELECT ph.full_name,
       SUM(si.quantity * si.unit_price) AS total_revenue,
       ROUND(SUM(si.quantity * si.unit_price)
             / COUNT(DISTINCT s.sale_id), 2) AS avg_transaction
FROM pharmacists ph
JOIN sales s       ON s.pharmacist_id = ph.pharmacist_id
JOIN sale_items si ON si.sale_id = s.sale_id
GROUP BY ph.full_name
HAVING SUM(si.quantity * si.unit_price) > 15000
ORDER BY total_revenue DESC;

-- Q7 :Who are the top 10 loyalty customers by total spend? Show name, phone, number of visits and total spent.
SELECT cu.full_name, cu.phone,
       COUNT(DISTINCT s.sale_id) AS visits,
       SUM(si.quantity * si.unit_price) AS total_spent
FROM customers cu
JOIN sales s       ON s.customer_id = cu.customer_id
JOIN sale_items si ON si.sale_id = s.sale_id
GROUP BY cu.customer_id, cu.full_name, cu.phone
ORDER BY total_spent DESC, cu.full_name
LIMIT 10;

-- Q8 :Print an itemized receipt for transaction TXN-7009:
--     date, branch, pharmacist, customer, each product with quantity, unit price and line total.
SELECT s.sale_datetime, b.branch_name, ph.full_name AS pharmacist,
       cu.full_name AS customer, p.product_name,
       si.quantity, si.unit_price,
       si.quantity * si.unit_price AS line_total
FROM sales s
JOIN branches b
ON b.branch_id = s.branch_id
JOIN pharmacists ph
ON ph.pharmacist_id = s.pharmacist_id
LEFT JOIN customers cu
ON cu.customer_id = s.customer_id
JOIN sale_items si
ON si.sale_id = s.sale_id
JOIN products p
ON p.product_id = si.product_id
WHERE s.transaction_code = 'TXN-7009';

-- Q9 :For Dawaya Smouha, list every product sold with its category and total quantity,
--     sorted by category and then by quantity (highest first).
SELECT c.category_name, p.product_name,
       SUM(si.quantity) AS total_quantity
FROM branches b
JOIN sales s       ON s.branch_id = b.branch_id
JOIN sale_items si ON si.sale_id = s.sale_id
JOIN products p    ON p.product_id = si.product_id
JOIN categories c  ON c.category_id = p.category_id
WHERE b.branch_name = 'Dawaya Smouha'
GROUP BY c.category_name, p.product_name
ORDER BY c.category_name, total_quantity DESC;

-- Q10 :List every branch with each of its pharmacists and the revenue each pharmacist handled.
--      Branches and pharmacists with no sales must still appear, with 0 revenue.
SELECT
    b.branch_name,
    ph.full_name AS pharmacist,
    COALESCE(
        SUM(si.quantity * si.unit_price), 0
    ) AS revenue

FROM branches b

LEFT JOIN pharmacists ph
    ON ph.branch_id = b.branch_id

LEFT JOIN sales s
    ON s.pharmacist_id = ph.pharmacist_id
    AND s.branch_id = b.branch_id

LEFT JOIN sale_items si
    ON si.sale_id = s.sale_id

GROUP BY
    b.branch_id,
    b.branch_name,
    ph.pharmacist_id,
    ph.full_name

ORDER BY
    b.branch_name,
    revenue DESC;
