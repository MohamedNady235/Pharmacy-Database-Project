/* =====================================================================
   Pharmacy Management Database - stored procedures
   Run after schema.sql and data.sql.
   ===================================================================== */

USE PharmacyDB;
GO

/* =========== 1) GET ALL MEDICINES =========== */
DROP PROCEDURE IF EXISTS GetAllMedicines;
GO
CREATE PROCEDURE GetAllMedicines
AS
BEGIN
    SELECT *
    FROM medicine;
END;
GO
EXEC GetAllMedicines;
GO

/* =========== 2) GET MEDICINES BY PRICE =========== */
DROP PROCEDURE IF EXISTS GetMedicinesByPrice;
GO
CREATE PROCEDURE GetMedicinesByPrice
    @Price DECIMAL(10,2)
AS
BEGIN
    SELECT *
    FROM medicine
    WHERE price >= @Price;
END;
GO
EXEC GetMedicinesByPrice 50;
GO

/* =========== 3) GET CUSTOMER PRESCRIPTIONS =========== */
DROP PROCEDURE IF EXISTS GetCustomerPrescriptions;
GO
CREATE PROCEDURE GetCustomerPrescriptions
    @CustomerID INT
AS
BEGIN
    SELECT c.name AS customer_name,
           p.prescription_id,
           p.date
    FROM customer c
    JOIN prescription p
    ON c.customer_id = p.customer_id
    WHERE c.customer_id = @CustomerID;
END;
GO
EXEC GetCustomerPrescriptions 1;
GO

/* =========== 4) GET SUPPLIER MEDICINES =========== */
DROP PROCEDURE IF EXISTS GetSupplierMedicines;
GO
CREATE PROCEDURE GetSupplierMedicines
    @SupplierID INT
AS
BEGIN
    SELECT s.name AS supplier_name,
           m.name AS medicine_name,
           m.price
    FROM supplier s
    JOIN medicine m
    ON s.supplier_id = m.supplier_id
    WHERE s.supplier_id = @SupplierID;
END;
GO
EXEC GetSupplierMedicines 1;
GO

/* =========== 5) GET PHARMACY MEDICINES =========== */
DROP PROCEDURE IF EXISTS GetPharmacyMedicines;
GO
CREATE PROCEDURE GetPharmacyMedicines
    @PharmacyID INT
AS
BEGIN
    SELECT pb.name AS pharmacy_name,
           m.name AS medicine_name,
           m.price,
           pm.stock
    FROM pharmacy_branch pb
    JOIN pharmacy_medicine pm
    ON pb.pharmacy_id = pm.pharmacy_id
    JOIN medicine m
    ON pm.medicine_id = m.medicine_id
    WHERE pb.pharmacy_id = @PharmacyID;
END;
GO
EXEC GetPharmacyMedicines 1;
GO

/* =========== 6) GET EXPENSIVE MEDICINES =========== */
DROP PROCEDURE IF EXISTS GetExpensiveMedicines;
GO
CREATE PROCEDURE GetExpensiveMedicines
AS
BEGIN
    SELECT *
    FROM medicine
    WHERE price > 50;
END;
GO
EXEC GetExpensiveMedicines;
GO

/* =========== 7) GET CUSTOMER ORDERS ===========
   The medicine moved to order_details, so the join goes through it. */
DROP PROCEDURE IF EXISTS GetCustomerOrders;
GO
CREATE PROCEDURE GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SELECT o.order_id,
           o.order_date,
           c.name AS customer_name,
           m.name AS medicine_name,
           od.quantity,
           od.unit_price
    FROM orders o
    JOIN customer c
    ON o.customer_id = c.customer_id
    JOIN order_details od
    ON o.order_id = od.order_id
    JOIN medicine m
    ON od.medicine_id = m.medicine_id
    WHERE c.customer_id = @CustomerID;
END;
GO
EXEC GetCustomerOrders 1;
GO

/* =========== 8) COUNT CUSTOMER ORDERS =========== */
DROP PROCEDURE IF EXISTS CountCustomerOrders;
GO
CREATE PROCEDURE CountCustomerOrders
    @CustomerID INT
AS
BEGIN
    SELECT COUNT(*) AS total_orders
    FROM orders
    WHERE customer_id = @CustomerID;
END;
GO
EXEC CountCustomerOrders 1;
GO

/* =========== 9) GET MEDICINE DETAILS =========== */
DROP PROCEDURE IF EXISTS GetMedicineDetails;
GO
CREATE PROCEDURE GetMedicineDetails
    @MedicineID INT
AS
BEGIN
    SELECT m.name AS medicine_name,
           m.price,
           s.name AS supplier_name,
           s.company
    FROM medicine m
    JOIN supplier s
    ON m.supplier_id = s.supplier_id
    WHERE m.medicine_id = @MedicineID;
END;
GO
EXEC GetMedicineDetails 1;
GO

/* =========== 10) GET PHARMACISTS =========== */
DROP PROCEDURE IF EXISTS GetPharmacists;
GO
CREATE PROCEDURE GetPharmacists
AS
BEGIN
    SELECT ph.name AS pharmacist_name,
           pb.name AS pharmacy_name,
           pb.city
    FROM pharmacist ph
    JOIN pharmacy_branch pb
    ON ph.pharmacy_id = pb.pharmacy_id;
END;
GO
EXEC GetPharmacists;
GO

/* =========== 11) GET ORDER TOTAL ===========
   The total is calculated from the order lines. */
DROP PROCEDURE IF EXISTS GetOrderTotal;
GO
CREATE PROCEDURE GetOrderTotal
    @OrderID INT
AS
BEGIN
    SELECT o.order_id,
           o.order_date,
           c.name AS customer_name,
           SUM(od.quantity * od.unit_price) AS order_total
    FROM orders o
    JOIN customer c
    ON o.customer_id = c.customer_id
    LEFT JOIN order_details od
    ON o.order_id = od.order_id
    WHERE o.order_id = @OrderID
    GROUP BY o.order_id, o.order_date, c.name;
END;
GO
EXEC GetOrderTotal 1;
GO

/* =========== 12) ADD ORDER LINE ===========
   A procedure that keeps the data consistent: it checks that the order
   and the medicine exist, and refuses a quantity below 1. */
DROP PROCEDURE IF EXISTS AddOrderLine;
GO
CREATE PROCEDURE AddOrderLine
    @OrderID    INT,
    @MedicineID INT,
    @Quantity   INT
AS
BEGIN
    IF @Quantity < 1
    BEGIN
        PRINT 'Quantity must be 1 or more.';
        RETURN;
    END;

    IF NOT EXISTS (SELECT 1 FROM orders WHERE order_id = @OrderID)
    BEGIN
        PRINT 'Order does not exist.';
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM order_details WHERE order_id = @OrderID AND medicine_id = @MedicineID)
    BEGIN
        UPDATE order_details
        SET quantity = quantity + @Quantity
        WHERE order_id = @OrderID AND medicine_id = @MedicineID;
    END
    ELSE
    BEGIN
        INSERT INTO order_details (order_id, medicine_id, quantity, unit_price)
        SELECT @OrderID, @MedicineID, @Quantity, price
        FROM medicine
        WHERE medicine_id = @MedicineID;
    END
END;
GO
EXEC AddOrderLine 1, 3, 2;
GO
SELECT * FROM vw_order_summary WHERE order_id = 1;
GO
