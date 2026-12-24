/* =====================================================================
   Pharmacy Management Database - views
   Run after schema.sql and data.sql.
   ===================================================================== */

USE PharmacyDB;
GO

/* =========== 1) SIMPLE VIEW =========== */
DROP VIEW IF EXISTS medicine_view;
GO
CREATE VIEW medicine_view
AS
SELECT medicine_id,
       name,
       price
FROM medicine;
GO
SELECT * FROM medicine_view;
GO

/* =========== 2) CUSTOMER PRESCRIPTION VIEW =========== */
DROP VIEW IF EXISTS customer_prescription_view;
GO
CREATE VIEW customer_prescription_view
AS
SELECT c.customer_id,
       c.name AS customer_name,
       p.prescription_id,
       p.date
FROM customer c
JOIN prescription p
ON c.customer_id = p.customer_id;
GO
SELECT * FROM customer_prescription_view;
GO

/* =========== 3) COMPLEX VIEW =========== */
DROP VIEW IF EXISTS prescription_report;
GO
CREATE VIEW prescription_report
AS
SELECT c.name AS customer_name,
       m.name AS medicine_name,
       pd.dose,
       pd.details,
       p.date
FROM customer c
JOIN prescription p
ON c.customer_id = p.customer_id
JOIN prescription_details pd
ON p.prescription_id = pd.prescription_id
JOIN medicine m
ON pd.medicine_id = m.medicine_id;
GO
SELECT * FROM prescription_report;
GO

/* =========== 4) SUPPLIER MEDICINE VIEW =========== */
DROP VIEW IF EXISTS supplier_medicine_view;
GO
CREATE VIEW supplier_medicine_view
AS
SELECT s.name AS supplier_name,
       s.company,
       m.name AS medicine_name,
       m.price
FROM supplier s
JOIN medicine m
ON s.supplier_id = m.supplier_id;
GO
SELECT * FROM supplier_medicine_view;
GO

/* =========== 5) PHARMACY INVENTORY VIEW =========== */
DROP VIEW IF EXISTS pharmacy_inventory;
GO
CREATE VIEW pharmacy_inventory
AS
SELECT pb.name AS pharmacy_name,
       pb.city,
       pb.street,
       m.name AS medicine_name,
       m.price,
       pm.stock
FROM pharmacy_branch pb
JOIN pharmacy_medicine pm
ON pb.pharmacy_id = pm.pharmacy_id
JOIN medicine m
ON pm.medicine_id = m.medicine_id;
GO
SELECT * FROM pharmacy_inventory;
GO

/* =========== 6) PHARMACIST BRANCH VIEW =========== */
DROP VIEW IF EXISTS pharmacist_branch_view;
GO
CREATE VIEW pharmacist_branch_view
AS
SELECT ph.name AS pharmacist_name,
       pb.name AS pharmacy_name,
       pb.city
FROM pharmacist ph
JOIN pharmacy_branch pb
ON ph.pharmacy_id = pb.pharmacy_id;
GO
SELECT * FROM pharmacist_branch_view;
GO

/* =========== 7) EXPENSIVE MEDICINES VIEW =========== */
DROP VIEW IF EXISTS expensive_medicines;
GO
CREATE VIEW expensive_medicines
AS
SELECT medicine_id,
       name,
       price
FROM medicine
WHERE price > 50
WITH CHECK OPTION;
GO
SELECT * FROM expensive_medicines;
GO

/* =========== 8) ORDER TOTAL VIEW ===========
   The order total is not stored on the order row: it is the sum of the
   order lines, so it is always correct and never needs updating. */
DROP VIEW IF EXISTS vw_order_summary;
GO
CREATE VIEW vw_order_summary
AS
SELECT o.order_id,
       o.order_date,
       c.customer_id,
       c.name  AS customer_name,
       pb.name AS pharmacy_name,
       COUNT(od.medicine_id)               AS lines,
       SUM(od.quantity)                    AS items,
       SUM(od.quantity * od.unit_price)    AS order_total
FROM orders o
JOIN customer c
ON o.customer_id = c.customer_id
JOIN pharmacy_branch pb
ON o.pharmacy_id = pb.pharmacy_id
LEFT JOIN order_details od
ON o.order_id = od.order_id
GROUP BY o.order_id, o.order_date, c.customer_id, c.name, pb.name;
GO
SELECT * FROM vw_order_summary;
GO

/* =========== 9) FULL ORDER VIEW ===========
   One row per order line, with the header fields repeated. */
DROP VIEW IF EXISTS vw_order_lines;
GO
CREATE VIEW vw_order_lines
AS
SELECT o.order_id,
       o.order_date,
       c.name  AS customer_name,
       m.name  AS medicine_name,
       od.quantity,
       od.unit_price,
       od.quantity * od.unit_price AS line_total
FROM orders o
JOIN customer c
ON o.customer_id = c.customer_id
JOIN order_details od
ON o.order_id = od.order_id
JOIN medicine m
ON od.medicine_id = m.medicine_id;
GO
SELECT * FROM vw_order_lines;
GO
