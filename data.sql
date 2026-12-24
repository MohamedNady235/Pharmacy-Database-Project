/* =====================================================================
   Pharmacy Management Database - sample data
   Run after schema.sql (it uses USE PharmacyDB).
   ===================================================================== */

USE PharmacyDB;
GO

INSERT INTO supplier (supplier_id, name, company) VALUES
(1, 'Global Pharma', 'GSK'),
(2, 'Med Supply', 'Pfizer'),
(3, 'Health Corp', 'Novartis'),
(4, 'LifeCare', 'Sanofi'),
(5, 'BioMed', 'AstraZeneca');
GO

INSERT INTO customer (customer_id, name, phone, address) VALUES
(1, 'Ahmed Ali', '01000000001', 'Nasr City, Cairo'),
(2, 'Sara Mohamed', '01000000002', 'Maadi, Cairo'),
(3, 'Omar Hassan', '01000000003', 'Dokki, Giza'),
(4, 'Mona Adel', '01000000004', 'Mohandessin, Giza'),
(5, 'Khaled Samy', '01000000005', 'Smouha, Alexandria'),
(6, 'Youssef Ali', '01000000006', 'Haram, Giza'),
(7, 'Nour Ahmed', '01000000007', 'Heliopolis, Cairo'),
(8, 'Hassan Tarek', '01000000008', '6th of October, Giza'),
(9, 'Salma Said', '01000000009', 'Zamalek, Cairo'),
(10, 'Ali Mostafa', '01000000010', 'Faisal, Giza'),
(11, 'Rania Hassan', '01000000011', 'Abbassia, Cairo'),
(12, 'Mostafa Adel', '01000000012', 'Shubra, Cairo'),
(13, 'Laila Fathy', '01000000013', 'New Cairo, Cairo'),
(14, 'Amr Gamal', '01000000014', 'Agouza, Giza'),
(15, 'Dina Ali', '01000000015', 'Sidi Gaber, Alexandria'),
(16, 'Heba Mohamed', '01000000016', 'Imbaba, Giza'),
(17, 'Mahmoud Saad', '01000000017', 'Downtown, Cairo'),
(18, 'Tamer Nabil', '01000000018', 'Sheikh Zayed, Giza'),
(19, 'Nada Yasser', '01000000019', 'El Marg, Cairo'),
(20, 'Karim Ashraf', '01000000020', 'El Tagamoa, Cairo');
GO

INSERT INTO pharmacy_branch (pharmacy_id, name, city, street) VALUES
(1, 'El Ezaby', 'Cairo', 'Nasr City'),
(2, 'Seif Pharmacy', 'Giza', 'Dokki'),
(3, '19011 Pharmacy', 'Cairo', 'Maadi'),
(4, 'Care Pharmacy', 'Alex', 'Smouha'),
(5, 'El Dawaa', 'Giza', 'Haram');
GO

INSERT INTO medicine (medicine_id, name, price, supplier_id) VALUES
(1, 'Panadol', 20, 1),
(2, 'Brufen', 30, 1),
(3, 'Aspirin', 15, 2),
(4, 'Amoxicillin', 45, 2),
(5, 'Cataflam', 25, 3),
(6, 'Voltaren', 35, 3),
(7, 'Augmentin', 60, 4),
(8, 'Zithromax', 70, 4),
(9, 'Flagyl', 22, 5),
(10, 'Antinal', 18, 5),
(11, 'Coldrex', 28, 1),
(12, 'Otrivin', 26, 2),
(13, 'Panadol Extra', 24, 3),
(14, 'Ketofan', 32, 4),
(15, 'Spasmo', 20, 5),
(16, 'Paracetamol', 12, 1),
(17, 'Ibuprofen', 30, 2),
(18, 'Vitamin C', 10, 3),
(19, 'Omega 3', 55, 4),
(20, 'Calcium', 40, 5);
GO

INSERT INTO pharmacist (pharmacist_id, name, pharmacy_id) VALUES
(1, 'Mona', 1), (2, 'Khaled', 1), (3, 'Youssef', 2), (4, 'Ali', 2), (5, 'Hassan', 3),
(6, 'Nour', 3), (7, 'Salma', 4), (8, 'Omar', 4), (9, 'Tamer', 5), (10, 'Rania', 5);
GO

INSERT INTO prescription (prescription_id, date, customer_id) VALUES
(1, '2026-04-01', 1),
(2, '2026-04-02', 2),
(3, '2026-04-03', 3),
(4, '2026-04-04', 4),
(5, '2026-04-05', 5),
(6, '2026-04-06', 6),
(7, '2026-04-07', 7),
(8, '2026-04-08', 8),
(9, '2026-04-09', 9),
(10, '2026-04-10', 10),
(11, '2026-04-11', 11),
(12, '2026-04-12', 12),
(13, '2026-04-13', 13),
(14, '2026-04-14', 14),
(15, '2026-04-15', 15),
(16, '2026-04-16', 16),
(17, '2026-04-17', 17),
(18, '2026-04-18', 18),
(19, '2026-04-19', 19),
(20, '2026-04-20', 20);
GO

/* Orders: customer n orders medicine n, from the branch that stocks it.
   order_date was not part of the original table; the dates below are
   sample values that follow the prescription dates. */
INSERT INTO orders (order_id, customer_id, pharmacy_id, order_date) VALUES
(1, 1, 1, '2026-04-21'),
(2, 2, 1, '2026-04-22'),
(3, 3, 1, '2026-04-23'),
(4, 4, 1, '2026-04-24'),
(5, 5, 2, '2026-04-25'),
(6, 6, 2, '2026-04-26'),
(7, 7, 2, '2026-04-27'),
(8, 8, 2, '2026-04-28'),
(9, 9, 3, '2026-04-29'),
(10, 10, 3, '2026-04-30'),
(11, 11, 3, '2026-05-01'),
(12, 12, 3, '2026-05-02'),
(13, 13, 4, '2026-05-03'),
(14, 14, 4, '2026-05-04'),
(15, 15, 4, '2026-05-05'),
(16, 16, 4, '2026-05-06'),
(17, 17, 5, '2026-05-07'),
(18, 18, 5, '2026-05-08'),
(19, 19, 5, '2026-05-09'),
(20, 20, 5, '2026-05-10');
GO

/* Order lines: one line per order. unit_price is the medicine price at
   the time of the order, which is why it is copied here instead of being
   read from medicine every time. */
INSERT INTO order_details (order_id, medicine_id, quantity, unit_price) VALUES
(1, 1, 2, 20.00),
(2, 2, 3, 30.00),
(3, 3, 1, 15.00),
(4, 4, 2, 45.00),
(5, 5, 3, 25.00),
(6, 6, 1, 35.00),
(7, 7, 2, 60.00),
(8, 8, 3, 70.00),
(9, 9, 1, 22.00),
(10, 10, 2, 18.00),
(11, 11, 3, 28.00),
(12, 12, 1, 26.00),
(13, 13, 2, 24.00),
(14, 14, 3, 32.00),
(15, 15, 1, 20.00),
(16, 16, 2, 12.00),
(17, 17, 3, 30.00),
(18, 18, 1, 10.00),
(19, 19, 2, 55.00),
(20, 20, 3, 40.00);
GO

INSERT INTO prescription_details (prescription_id, medicine_id, dose, details) VALUES
(1, 1, '2/day', 'after food'),
(2, 2, '1/day', 'before sleep'),
(3, 3, '3/day', 'after food'),
(4, 4, '2/day', 'before sleep'),
(5, 5, '1/day', 'after food'),
(6, 6, '3/day', 'before sleep'),
(7, 7, '2/day', 'after food'),
(8, 8, '1/day', 'before sleep'),
(9, 9, '3/day', 'after food'),
(10, 10, '2/day', 'before sleep'),
(11, 11, '1/day', 'after food'),
(12, 12, '3/day', 'before sleep'),
(13, 13, '2/day', 'after food'),
(14, 14, '1/day', 'before sleep'),
(15, 15, '3/day', 'after food'),
(16, 16, '2/day', 'before sleep'),
(17, 17, '1/day', 'after food'),
(18, 18, '3/day', 'before sleep'),
(19, 19, '2/day', 'after food'),
(20, 20, '1/day', 'before sleep');
GO

INSERT INTO pharmacy_medicine (pharmacy_id, medicine_id, stock) VALUES
(1, 1, 10),
(1, 2, 17),
(1, 3, 24),
(1, 4, 31),
(2, 5, 38),
(2, 6, 45),
(2, 7, 12),
(2, 8, 19),
(3, 9, 26),
(3, 10, 33),
(3, 11, 40),
(3, 12, 47),
(4, 13, 14),
(4, 14, 21),
(4, 15, 28),
(4, 16, 35),
(5, 17, 42),
(5, 18, 49),
(5, 19, 16),
(5, 20, 23);
GO
