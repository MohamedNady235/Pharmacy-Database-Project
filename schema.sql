/* =====================================================================
   Pharmacy Management Database - schema
   SQL Server (T-SQL)
   Run this file first, then data.sql, then queries.sql / views.sql /
   procedures.sql.
   ===================================================================== */

IF DB_ID('PharmacyDB') IS NULL
    CREATE DATABASE PharmacyDB;
GO

USE PharmacyDB;
GO

/* Drop in reverse dependency order so the script can be re-run */
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS prescription_details;
DROP TABLE IF EXISTS prescription;
DROP TABLE IF EXISTS pharmacy_medicine;
DROP TABLE IF EXISTS pharmacist;
DROP TABLE IF EXISTS medicine;
DROP TABLE IF EXISTS pharmacy_branch;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS supplier;
GO

CREATE TABLE supplier
(
    supplier_id INT PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    company     VARCHAR(50) NOT NULL
);

CREATE TABLE customer
(
    customer_id INT PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    phone       VARCHAR(20) NOT NULL UNIQUE,
    address     VARCHAR(150) NULL      -- delivery address (added: orders can be delivered)
);

CREATE TABLE pharmacy_branch
(
    pharmacy_id INT PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    city        VARCHAR(50) NOT NULL,
    street      VARCHAR(50) NOT NULL
);

CREATE TABLE medicine
(
    medicine_id INT PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    price       DECIMAL(10,2) NOT NULL CHECK (price > 0),
    supplier_id INT NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id)
);

CREATE TABLE pharmacist
(
    pharmacist_id INT PRIMARY KEY,
    name          VARCHAR(50) NOT NULL,
    pharmacy_id   INT NOT NULL,
    FOREIGN KEY (pharmacy_id) REFERENCES pharmacy_branch(pharmacy_id)
);

CREATE TABLE prescription
(
    prescription_id INT PRIMARY KEY,
    date            DATE NOT NULL,
    customer_id     INT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);

/* The order is now a real header row: it has its own id and a date.
   The medicine lines live in order_details. */
CREATE TABLE orders
(
    order_id    INT PRIMARY KEY,
    customer_id INT NOT NULL,
    pharmacy_id INT NOT NULL,
    order_date  DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (pharmacy_id) REFERENCES pharmacy_branch(pharmacy_id)
);

/* One row per medicine line on an order. The order total is the sum of
   quantity * unit_price over these lines (see vw_order_summary). */
CREATE TABLE order_details
(
    order_id    INT NOT NULL,
    medicine_id INT NOT NULL,
    quantity    INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price  DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, medicine_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (medicine_id) REFERENCES medicine(medicine_id)
);

CREATE TABLE prescription_details
(
    prescription_id INT NOT NULL,
    medicine_id     INT NOT NULL,
    dose            VARCHAR(50) NOT NULL,
    details         VARCHAR(100) NULL,
    PRIMARY KEY (prescription_id, medicine_id),
    FOREIGN KEY (prescription_id) REFERENCES prescription(prescription_id),
    FOREIGN KEY (medicine_id) REFERENCES medicine(medicine_id)
);

CREATE TABLE pharmacy_medicine
(
    pharmacy_id INT NOT NULL,
    medicine_id INT NOT NULL,
    stock       INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    PRIMARY KEY (pharmacy_id, medicine_id),
    FOREIGN KEY (pharmacy_id) REFERENCES pharmacy_branch(pharmacy_id),
    FOREIGN KEY (medicine_id) REFERENCES medicine(medicine_id)
);
GO
