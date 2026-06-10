-- ============================================================
--  SCHEMA  |  E-Commerce Sample Database
--  Engine  :  SQLite (compatible with PostgreSQL with minor tweaks)
-- ============================================================

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- ------------------------------------------------------------
--  DEPARTMENTS
-- ------------------------------------------------------------
CREATE TABLE departments (
    department_id   INTEGER PRIMARY KEY,
    name            TEXT    NOT NULL,
    location        TEXT    NOT NULL
);

-- ------------------------------------------------------------
--  EMPLOYEES
-- ------------------------------------------------------------
CREATE TABLE employees (
    employee_id     INTEGER PRIMARY KEY,
    first_name      TEXT    NOT NULL,
    last_name       TEXT    NOT NULL,
    email           TEXT    UNIQUE NOT NULL,
    department_id   INTEGER REFERENCES departments(department_id),
    hire_date       DATE    NOT NULL,
    salary          NUMERIC(10,2) NOT NULL
);

-- ------------------------------------------------------------
--  CUSTOMERS
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id     INTEGER PRIMARY KEY,
    first_name      TEXT    NOT NULL,
    last_name       TEXT    NOT NULL,
    email           TEXT    UNIQUE NOT NULL,
    city            TEXT    NOT NULL,
    country         TEXT    NOT NULL,
    created_at      DATE    NOT NULL
);

-- ------------------------------------------------------------
--  CATEGORIES
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id     INTEGER PRIMARY KEY,
    name            TEXT    NOT NULL,
    description     TEXT
);

-- ------------------------------------------------------------
--  PRODUCTS
-- ------------------------------------------------------------
CREATE TABLE products (
    product_id      INTEGER PRIMARY KEY,
    name            TEXT    NOT NULL,
    category_id     INTEGER REFERENCES categories(category_id),
    price           NUMERIC(10,2) NOT NULL,
    stock           INTEGER NOT NULL DEFAULT 0
);

-- ------------------------------------------------------------
--  ORDERS
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id        INTEGER PRIMARY KEY,
    customer_id     INTEGER REFERENCES customers(customer_id),
    employee_id     INTEGER REFERENCES employees(employee_id),  -- sales rep
    order_date      DATE    NOT NULL,
    status          TEXT    NOT NULL CHECK(status IN ('pending','shipped','delivered','cancelled'))
);

-- ------------------------------------------------------------
--  ORDER ITEMS
-- ------------------------------------------------------------
CREATE TABLE order_items (
    item_id         INTEGER PRIMARY KEY,
    order_id        INTEGER REFERENCES orders(order_id),
    product_id      INTEGER REFERENCES products(product_id),
    quantity        INTEGER NOT NULL CHECK(quantity > 0),
    unit_price      NUMERIC(10,2) NOT NULL   -- price at time of sale
);
