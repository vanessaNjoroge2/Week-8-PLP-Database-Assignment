# E-Commerce Database Management System

## Overview

This project is a relational database management system (RDBMS) designed for an **E-commerce Store**.
It supports product management, customer management, order tracking, and payment processing.

The database is implemented in **MySQL** and follows best practices with primary keys, foreign keys, and relationship constraints.

---

## Features

* **Products**: Store product details such as name, price, and stock.
* **Customers**: Manage customer information including contact details.
* **Orders**: Track orders placed by customers.
* **Order Items**: Store items belonging to each order (supports multiple products per order).
* **Payments**: Record payment details for each order.

---

## Schema Overview

Key relationships:

* A **customer** can place many **orders**.
* An **order** can include multiple **products**.
* Each **order** has one or more **payments** linked.

---

## How to Use

1. Clone or download this repository.

2. Open MySQL Workbench (or any MySQL client).

3. Run the SQL script:

   ```sql
   SOURCE ecommerce_schema.sql;
   ```

4. Verify database creation using:

   ```sql
   SHOW DATABASES;
   USE ecommerce_db;
   SHOW TABLES;
   ```

---

## Deliverables

* `ecommerce_schema.sql` → Contains all `CREATE DATABASE`, `CREATE TABLE`, and constraints.
* `README.md` → This file, explaining setup and usage.

---

## Notes

* Make sure MySQL server is running before executing the script.
* You can insert test data using `INSERT INTO` statements after creating the schema.

---

## Author

Vanessa Wanjiru
Database PLP Week 8 Assignment
