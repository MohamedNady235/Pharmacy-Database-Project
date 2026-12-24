/* =====================================================================
   Pharmacy Management Database - queries
   Run after schema.sql and data.sql.
   T-SQL (SQL Server). Every query below runs against the fixed schema:
   orders is the order header (order_id, customer_id, pharmacy_id,
   order_date) and order_details holds the medicine lines.
   ===================================================================== */

USE PharmacyDB;
GO

/* =========================
   0) Quick look at the tables
   ========================= */
SELECT * FROM supplier;
SELECT * FROM customer;
SELECT * FROM pharmacy_branch;
SELECT * FROM medicine;
SELECT * FROM pharmacist;
SELECT * FROM prescription;
SELECT * FROM orders;
SELECT * FROM order_details;
SELECT * FROM prescription_details;
SELECT * FROM pharmacy_medicine;
GO

/* =========================
   1) SELECT بسيط
   ========================= */

-- أسماء العملاء بس
SELECT name FROM customer;

-- أدوية سعرها أكبر من 30
SELECT *
FROM medicine
WHERE price > 30;

-- عملاء رقمهم بين 5 و 15
SELECT *
FROM customer
WHERE customer_id > 5 AND customer_id < 15;

-- الأدوية اللي سعرها أقل من 15 أو أكبر من 50
SELECT *
FROM medicine
WHERE price < 15 OR price > 50;

-- الفروع اللي في القاهرة أو الجيزة
SELECT *
FROM pharmacy_branch
WHERE city = 'Cairo' OR city = 'Giza';

-- الأدوية اللي سعرها أكبر من 20 وموردها 1 أو 2
SELECT *
FROM medicine
WHERE price > 20 AND (supplier_id = 1 OR supplier_id = 2);

-- الوصفات الطبية للعملاء اللي رقمهم أقل من 10 أو أكبر من 15
SELECT *
FROM prescription
WHERE customer_id < 10 OR customer_id > 15;

-- الصيادلة اللي شغالين في فرع رقم 1 أو 2 واسمهم فيه حرف "a"
SELECT *
FROM pharmacist
WHERE (pharmacy_id = 1 OR pharmacy_id = 2)
  AND name LIKE '%a%';

-- الأدوية اللي سعرها بين 20 و 60 وموردها 3 أو 4
SELECT *
FROM medicine
WHERE price BETWEEN 20 AND 60
  AND (supplier_id = 3 OR supplier_id = 4);

-- عنوان العميل (عمود جديد) للعملاء اللي عندهم عنوان مسجّل
SELECT customer_id, name, address
FROM customer
WHERE address IS NOT NULL;

/* =========================
   2) DISTINCT
   ========================= */

-- المدن المختلفة للفروع
SELECT DISTINCT city
FROM pharmacy_branch;

/* =========================
   3) Aggregate Functions
   ========================= */

-- عدد العملاء
SELECT COUNT(*) AS total_customers FROM customer;

-- أعلى سعر دواء
SELECT MAX(price) AS max_price FROM medicine;

-- أقل سعر
SELECT MIN(price) AS min_price FROM medicine;

-- متوسط السعر
SELECT AVG(price) AS avg_price FROM medicine;

-- مجموع الأسعار
SELECT SUM(price) AS sum_price FROM medicine;

/* =========================
   4) GROUP BY
   ========================= */

-- عدد الأدوية لكل مورد
SELECT supplier_id, COUNT(*) AS total_medicines
FROM medicine
GROUP BY supplier_id;

-- متوسط السعر لكل مورد
SELECT supplier_id, AVG(price) AS avg_price
FROM medicine
GROUP BY supplier_id;

/* =========================
   5) HAVING
   ========================= */

-- الموردين اللي عندهم أكتر من 3 أدوية
SELECT supplier_id, COUNT(*) AS total_medicines
FROM medicine
GROUP BY supplier_id
HAVING COUNT(*) > 3;

/* =========================
   6) ORDER BY
   ========================= */

-- ترتيب الأدوية حسب السعر تنازلي
SELECT *
FROM medicine
ORDER BY price DESC;

-- العملاء اللي طلبوا أدوية
SELECT DISTINCT customer_id
FROM orders;

-- عدد الطلبات لكل عميل
SELECT customer_id, COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id
ORDER BY total_orders DESC;

-- الأدوية الموجودة في فرع رقم 1
SELECT medicine_id
FROM pharmacy_medicine
WHERE pharmacy_id = 1;

-- مجموع اسعار الادويه لكل مورد
SELECT supplier_id, SUM(price) AS total_price
FROM medicine
GROUP BY supplier_id;

-- عدد الوصفات الطبية لكل عميل
SELECT customer_id, COUNT(*) AS total_prescriptions
FROM prescription
GROUP BY customer_id;

/* =========================
   7) JOINs
   ========================= */

/* INNER JOIN */
SELECT m.name AS medicine_name,
       s.name AS supplier_name
FROM medicine m
INNER JOIN supplier s
ON m.supplier_id = s.supplier_id;

/* THREE TABLE JOIN */
SELECT c.name AS customer_name,
       m.name AS medicine_name,
       pd.dose
FROM customer c
JOIN prescription p
ON c.customer_id = p.customer_id
JOIN prescription_details pd
ON p.prescription_id = pd.prescription_id
JOIN medicine m
ON pd.medicine_id = m.medicine_id;

/* LEFT OUTER JOIN — كل عميل ولو مفيش عنده طلبات */
SELECT c.name,
       o.order_id
FROM customer c
LEFT OUTER JOIN orders o
ON c.customer_id = o.customer_id;

/* RIGHT OUTER JOIN — كل دواء ولو مبيتباعش في أي طلب */
SELECT od.order_id,
       m.name
FROM order_details od
RIGHT OUTER JOIN medicine m
ON od.medicine_id = m.medicine_id;

/* FULL OUTER JOIN */
SELECT c.name,
       o.order_id
FROM customer c
FULL OUTER JOIN orders o
ON c.customer_id = o.customer_id;

/* SELF JOIN */
SELECT p1.name AS pharmacist1,
       p2.name AS pharmacist2,
       p1.pharmacy_id
FROM pharmacist p1
JOIN pharmacist p2
ON p1.pharmacy_id = p2.pharmacy_id
  AND p1.pharmacist_id <> p2.pharmacist_id;

/* FOUR TABLE JOIN — الطلب كامل: العميل والفرع واسم الدواء */
SELECT o.order_id,
       o.order_date,
       c.name  AS customer_name,
       pb.name AS pharmacy_name,
       m.name  AS medicine_name,
       od.quantity,
       od.unit_price
FROM orders o
JOIN customer c
ON o.customer_id = c.customer_id
JOIN pharmacy_branch pb
ON o.pharmacy_id = pb.pharmacy_id
JOIN order_details od
ON o.order_id = od.order_id
JOIN medicine m
ON od.medicine_id = m.medicine_id;

/* =========================
   8) SUB QUERIES
   ========================= */

/* عرض الأدوية الأغلى من متوسط الأسعار */
SELECT name, price
FROM medicine
WHERE price >
(
    SELECT AVG(price)
    FROM medicine
);

/* عرض أغلى دواء */
SELECT name, price
FROM medicine
WHERE price =
(
    SELECT MAX(price)
    FROM medicine
);

/* عرض أرخص دواء */
SELECT name, price
FROM medicine
WHERE price =
(
    SELECT MIN(price)
    FROM medicine
);

/* عرض العملاء الذين طلبوا دواء معين (medicine_id = 2)
   الدواء بقى في order_details مش في orders */
SELECT name
FROM customer
WHERE customer_id IN
(
    SELECT o.customer_id
    FROM orders o
    JOIN order_details od
    ON o.order_id = od.order_id
    WHERE od.medicine_id = 2
);

/* عرض العملاء الذين لديهم طلبات */
SELECT name
FROM customer
WHERE customer_id IN
(
    SELECT customer_id
    FROM orders
);

/* عرض العملاء الذين ليس لديهم طلبات */
SELECT name
FROM customer
WHERE customer_id NOT IN
(
    SELECT customer_id
    FROM orders
);

/* عرض الموردين الذين يوفرون أدوية سعرها أكبر من 50 */
SELECT name
FROM supplier
WHERE supplier_id IN
(
    SELECT supplier_id
    FROM medicine
    WHERE price > 50
);

/* عرض العميل صاحب أكبر عدد طلبات */
SELECT name
FROM customer
WHERE customer_id =
(
    SELECT TOP 1 customer_id
    FROM orders
    GROUP BY customer_id
    ORDER BY COUNT(*) DESC
);

/* عرض الصيدليات التي تحتوي على دواء معين */
SELECT name
FROM pharmacy_branch
WHERE pharmacy_id IN
(
    SELECT pharmacy_id
    FROM pharmacy_medicine
    WHERE medicine_id = 1
);

/* عرض الأدوية الموجودة في نفس روشتة دواء معين */
SELECT name
FROM medicine
WHERE medicine_id IN
(
    SELECT medicine_id
    FROM prescription_details
    WHERE prescription_id =
    (
        SELECT prescription_id
        FROM prescription_details
        WHERE medicine_id = 1
    )
);

/* HAVING + SUBQUERY */
SELECT supplier_id,
       COUNT(*) AS total_medicines
FROM medicine
GROUP BY supplier_id
HAVING COUNT(*) >
(
    SELECT AVG(total_count)
    FROM
    (
        SELECT COUNT(*) AS total_count
        FROM medicine
        GROUP BY supplier_id
    ) AS avg_table
);

/* ANY OPERATOR */
SELECT name, price
FROM medicine
WHERE price > ANY
(
    SELECT price
    FROM medicine
    WHERE supplier_id = 1
);

/* ALL OPERATOR */
SELECT name, price
FROM medicine
WHERE price > ALL
(
    SELECT price
    FROM medicine
    WHERE supplier_id = 1
);

/* EXISTS */
SELECT name
FROM customer c
WHERE EXISTS
(
    SELECT *
    FROM orders o
    WHERE c.customer_id = o.customer_id
);

/* NOT EXISTS */
SELECT name
FROM customer c
WHERE NOT EXISTS
(
    SELECT *
    FROM orders o
    WHERE c.customer_id = o.customer_id
);

/* =========================
   9) طلبات بمجموعها (العمود اللي كان ناقص)
   ========================= */

/* إجمالي كل طلب من سطور الطلب */
SELECT o.order_id,
       o.order_date,
       c.name AS customer_name,
       SUM(od.quantity * od.unit_price) AS order_total
FROM orders o
JOIN customer c
ON o.customer_id = c.customer_id
JOIN order_details od
ON o.order_id = od.order_id
GROUP BY o.order_id, o.order_date, c.name
ORDER BY order_total DESC;

/* إجمالي مشتريات كل عميل */
SELECT c.customer_id,
       c.name,
       COUNT(DISTINCT o.order_id)          AS orders,
       SUM(od.quantity * od.unit_price)    AS total_spent
FROM customer c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_details od
ON o.order_id = od.order_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;

/* إيراد كل فرع */
SELECT pb.name AS pharmacy_name,
       COUNT(DISTINCT o.order_id)       AS orders,
       SUM(od.quantity * od.unit_price) AS revenue
FROM pharmacy_branch pb
JOIN orders o
ON pb.pharmacy_id = o.pharmacy_id
JOIN order_details od
ON o.order_id = od.order_id
GROUP BY pb.name
ORDER BY revenue DESC;

/* الدواء الأكثر مبيعًا (بالكمية) */
SELECT m.name,
       SUM(od.quantity) AS units_sold
FROM order_details od
JOIN medicine m
ON od.medicine_id = m.medicine_id
GROUP BY m.name
ORDER BY units_sold DESC;

/* إيراد الشهر */
SELECT FORMAT(o.order_date, 'yyyy-MM') AS month,
       COUNT(DISTINCT o.order_id)      AS orders,
       SUM(od.quantity * od.unit_price) AS revenue
FROM orders o
JOIN order_details od
ON o.order_id = od.order_id
GROUP BY FORMAT(o.order_date, 'yyyy-MM')
ORDER BY month;

/* طلبات بدون سطور (المفروض مفيش، بس بتثبت إن الـ FK شغال) */
SELECT o.order_id
FROM orders o
LEFT JOIN order_details od
ON o.order_id = od.order_id
WHERE od.order_id IS NULL;
GO
