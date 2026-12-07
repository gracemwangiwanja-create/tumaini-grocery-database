# Tumaini Grocery Shop Database

A relational database for a small grocery shop in Kenya. It tracks suppliers, products and stock, restocking purchases, customer sales, staff, and cash or M-Pesa payments. Built in **MySQL** (and also in Microsoft Access).

> Group project (Group 4) for **SCO206 Database Systems**, Kenyatta University, 2026.
> Group members: James Wamaguru, Wanja Mwangi, Sheeana Boy, Matthias Muuo, Rael Nicole.

---

## Entity-relationship diagram

![Tumaini Grocery ERD](ERD.png)

## Tables

| Table | What it stores | Links to |
|---|---|---|
| `supplier` | Companies the shop buys from | |
| `customer` | Shop customers | |
| `employee` | Owner and shop assistants | |
| `product` | Items for sale, with cost price, selling price and stock | supplier |
| `purchase` | Restocking orders from suppliers | supplier, employee |
| `purchaseitem` | Each product line in a purchase | purchase, product |
| `sale` | A customer sale | customer, employee |
| `saleitem` | Each product line in a sale | sale, product |
| `payment` | Cash or M-Pesa payment for a sale | sale |

All primary keys, foreign keys and relationships are defined in the script, along with 7 sample records per table. All amounts are in Kenya Shillings (KSh).

## Example queries in the script

- **Low-stock report**: products with fewer than 20 items left
- **Daily sales report**: each sale, who served it and how it was paid (3-table join)
- **Supplier purchases report**: what was bought from each supplier (4-table join)
- **Profit per item sold**: revenue minus cost, using a computed field

## How to run

1. Install **MySQL 8** (MySQL Workbench is the easiest way).
2. Open `tumaini_grocery.sql` in MySQL Workbench and run the whole script.

The script creates the `tumaini_grocery` database, builds the tables, inserts the sample data and runs the queries.

## Skills shown

Database design (ER modelling, normalisation, primary and foreign keys), SQL DDL and DML, multi-table joins, computed fields, and teamwork.
