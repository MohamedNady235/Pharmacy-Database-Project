# Pharmacy Management Database (SQL Server)

A relational database for a pharmacy chain: suppliers, medicines, branches, pharmacists, customers, prescriptions and orders. Built in T-SQL for SQL Server, with a full schema, sample data, 60+ queries, 9 views and 12 stored procedures.

![Entity relationship diagram](erd.png)

## What is in this repo

| File | What it contains |
|---|---|
| [`schema.sql`](schema.sql) | Creates the database and the 10 tables with their keys, checks and foreign keys. Safe to re-run. |
| [`data.sql`](data.sql) | Sample data: 5 suppliers, 20 customers, 5 branches, 20 medicines, 10 pharmacists, 20 prescriptions and 20 orders with their lines. |
| [`queries.sql`](queries.sql) | The query practice: simple `SELECT`, `DISTINCT`, aggregates, `GROUP BY`, `HAVING`, `ORDER BY`, every kind of join, subqueries (`IN`, `NOT IN`, `EXISTS`, `NOT EXISTS`, `ANY`, `ALL`, nested) and the revenue queries. |
| [`views.sql`](views.sql) | 9 views, including the order summary that calculates each order's total. |
| [`procedures.sql`](procedures.sql) | 12 stored procedures, including one that adds an order line and keeps the price and quantity consistent. |
| `erd.png` | The ERD above. |

## How to run it

1. Open SQL Server Management Studio (or Azure Data Studio) and connect to your server.
2. Run `schema.sql` — it creates the `PharmacyDB` database and its tables.
3. Run `data.sql` to fill it with the sample data.
4. Run `views.sql` and `procedures.sql`.
5. `queries.sql` is the practice file: run it section by section.

Every file starts with `USE PharmacyDB;`, so you can open them in any order after the schema.

## Tables

| Table | Rows (sample) | What it holds |
|---|---:|---|
| `supplier` | 5 | The companies that supply medicines. |
| `customer` | 20 | Customers, with phone and delivery address. |
| `pharmacy_branch` | 5 | The branches of the chain (name, city, street). |
| `medicine` | 20 | Medicines with price and supplier. |
| `pharmacist` | 10 | Pharmacists and the branch they work in. |
| `prescription` | 20 | A prescription: date and customer. |
| `prescription_details` | 20 | The medicines on a prescription, with dose and instructions. |
| `orders` | 20 | The order header: order id, customer, branch, order date. |
| `order_details` | 20 | The order lines: medicine, quantity and the unit price at the time of the order. |
| `pharmacy_medicine` | 20 | Which medicine each branch stocks, and how much of it. |

## What I changed in the schema, and why

The starting script had a few gaps that would bite in real use. These are the fixes, all visible in `schema.sql`:

**1. `orders` was not an order, it was a link table.**
It was `orders(customer_id, medicine_id)` with a composite primary key and nothing else. That means no order id, no date, no total, no branch, and a customer could never order the same medicine twice because the primary key would block it. It is now split in two:

- `orders(order_id, customer_id, pharmacy_id, order_date)` — one row per order.
- `order_details(order_id, medicine_id, quantity, unit_price)` — one row per medicine line.

The unit price is copied onto the line, so an old order keeps the price it was sold at when the medicine's price changes later.

**2. `customer` had no address.**
An order that has to be delivered had nowhere to go. `address` is now a column on `customer`.

**3. The order total was missing.**
There was no total anywhere. It is now calculated from the order lines by the view `vw_order_summary`:

```sql
SELECT o.order_id, SUM(od.quantity * od.unit_price) AS order_total
FROM orders o JOIN order_details od ON o.order_id = od.order_id
GROUP BY o.order_id;
```

It is a view rather than a column on `orders` on purpose: SQL Server does not allow an aggregate in a computed column, and a total stored on the row goes wrong the moment a line is added or its quantity changes. The view is always right.

**4. `pharmacy_medicine` had no stock.**
It said which branch carries which medicine but not how many. `stock` is now a column with a `CHECK (stock >= 0)`.

**5. Constraints and re-runs.**
`NOT NULL` on the columns that must be filled, `CHECK` on prices, quantities and stock, `UNIQUE` on the customer phone, and `DROP TABLE IF EXISTS` at the top of `schema.sql` so the script can be run again without dropping the database by hand. Every view and procedure is dropped before it is created, so `views.sql` and `procedures.sql` are also safe to re-run.

**6. Queries that read `orders.medicine_id`.**
They now go through `order_details`, because the medicine is no longer on the order header. That is the `LEFT OUTER JOIN`, `RIGHT OUTER JOIN`, `FULL OUTER JOIN`, "customers who ordered medicine 2", `EXISTS`/`NOT EXISTS` and `GetCustomerOrders` examples.

## Notes on the sample data

- The 20 orders, their dates, the quantities and the customer addresses are sample values. The original script had no order dates and no address column at all, so there was nothing to copy: I generated them to match the rest of the data (customer *n* orders medicine *n*, from the branch that stocks it, the day after their prescription).
- The prices, medicines, suppliers, branches and pharmacists are exactly as they were in the original script.
- Medicine prices are per unit in EGP.

## Worth adding next

- A `doctor` table, and a link from `prescription` to the doctor who wrote it.
- Link an order to the prescription it comes from, so a pharmacist can check the order against the prescription.
- Triggers or transactions around stock: `AddOrderLine` does not decrease `pharmacy_medicine.stock` yet.
- Indexes on the foreign keys (`orders.customer_id`, `order_details.medicine_id`, ...) — SQL Server only indexes primary keys automatically.
- A `v_order_total` stored column with a trigger, if the total has to be read very often.

## Author

**Mohamed Nady Mousa**

[GitHub](https://github.com/MohamedNady235) | [LinkedIn](https://www.linkedin.com/in/mohamed-nady-36449b381/)

## License

MIT — see [LICENSE](LICENSE).
