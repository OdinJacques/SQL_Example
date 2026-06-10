-- ============================================================
--  SEEDS  |  Mock data for e-commerce sample DB
-- ============================================================

-- ------------------------------------------------------------
--  DEPARTMENTS
-- ------------------------------------------------------------
INSERT INTO departments VALUES
  (1, 'Sales',        'New York'),
  (2, 'Engineering',  'San Francisco'),
  (3, 'Marketing',    'Chicago'),
  (4, 'Support',      'Austin');

-- ------------------------------------------------------------
--  EMPLOYEES
-- ------------------------------------------------------------
INSERT INTO employees VALUES
  (1,  'Alice',   'Nguyen',   'alice.nguyen@shop.com',   1, '2019-03-15', 72000),
  (2,  'Bob',     'Martinez', 'bob.martinez@shop.com',   1, '2020-07-01', 65000),
  (3,  'Carol',   'Smith',    'carol.smith@shop.com',    2, '2018-11-20', 95000),
  (4,  'David',   'Lee',      'david.lee@shop.com',      2, '2021-01-10', 88000),
  (5,  'Eva',     'Johnson',  'eva.johnson@shop.com',    3, '2020-05-22', 70000),
  (6,  'Frank',   'Brown',    'frank.brown@shop.com',    4, '2022-08-14', 58000),
  (7,  'Grace',   'Wilson',   'grace.wilson@shop.com',   1, '2017-09-03', 80000),
  (8,  'Henry',   'Taylor',   'henry.taylor@shop.com',   3, '2023-02-28', 62000);

-- ------------------------------------------------------------
--  CUSTOMERS
-- ------------------------------------------------------------
INSERT INTO customers VALUES
  (1,  'Liam',    'Parker',   'liam.parker@mail.com',    'New York',     'USA',    '2021-01-05'),
  (2,  'Olivia',  'Flores',   'olivia.flores@mail.com',  'Los Angeles',  'USA',    '2021-03-18'),
  (3,  'Noah',    'Kim',      'noah.kim@mail.com',        'Toronto',      'Canada', '2021-06-22'),
  (4,  'Emma',    'Patel',    'emma.patel@mail.com',      'London',       'UK',     '2022-01-30'),
  (5,  'Oliver',  'Chen',     'oliver.chen@mail.com',     'Sydney',       'Australia','2022-04-11'),
  (6,  'Ava',     'Garcia',   'ava.garcia@mail.com',      'Mexico City',  'Mexico', '2022-07-09'),
  (7,  'Ethan',   'Müller',   'ethan.muller@mail.com',    'Berlin',       'Germany','2022-09-14'),
  (8,  'Sophia',  'Russo',    'sophia.russo@mail.com',    'Rome',         'Italy',  '2023-01-20'),
  (9,  'Mason',   'Singh',    'mason.singh@mail.com',     'Mumbai',       'India',  '2023-03-05'),
  (10, 'Isabella','Johansson','isabella.j@mail.com',      'Stockholm',    'Sweden', '2023-05-17'),
  (11, 'Lucas',   'Dubois',   'lucas.dubois@mail.com',    'Paris',        'France', '2023-08-01'),
  (12, 'Mia',     'Tanaka',   'mia.tanaka@mail.com',      'Tokyo',        'Japan',  '2023-10-29');

-- ------------------------------------------------------------
--  CATEGORIES
-- ------------------------------------------------------------
INSERT INTO categories VALUES
  (1, 'Electronics',  'Phones, laptops, gadgets'),
  (2, 'Clothing',     'Apparel for all ages'),
  (3, 'Books',        'Fiction, non-fiction, textbooks'),
  (4, 'Home & Garden','Furniture, tools, decor'),
  (5, 'Sports',       'Equipment and activewear');

-- ------------------------------------------------------------
--  PRODUCTS
-- ------------------------------------------------------------
INSERT INTO products VALUES
  (1,  'Wireless Headphones',  1,  89.99,  120),
  (2,  'Mechanical Keyboard',  1, 129.99,   75),
  (3,  '4K Monitor',           1, 349.99,   40),
  (4,  'USB-C Hub',            1,  39.99,  200),
  (5,  'Running Shoes',        5,  79.99,   90),
  (6,  'Yoga Mat',             5,  29.99,  150),
  (7,  'Denim Jacket',         2,  59.99,   60),
  (8,  'Cotton T-Shirt',       2,  19.99,  300),
  (9,  'The Pragmatic Programmer', 3, 44.99, 80),
  (10, 'Clean Code',           3,  39.99,   95),
  (11, 'Standing Desk',        4, 499.99,   25),
  (12, 'Desk Lamp',            4,  34.99,  110),
  (13, 'Bluetooth Speaker',    1,  59.99,   85),
  (14, 'Resistance Bands Set', 5,  24.99,  175),
  (15, 'Fleece Hoodie',        2,  49.99,   70);

-- ------------------------------------------------------------
--  ORDERS
-- ------------------------------------------------------------
INSERT INTO orders VALUES
  (1,  1,  1, '2023-01-12', 'delivered'),
  (2,  2,  2, '2023-02-05', 'delivered'),
  (3,  3,  1, '2023-02-20', 'delivered'),
  (4,  4,  7, '2023-03-08', 'cancelled'),
  (5,  5,  2, '2023-04-14', 'delivered'),
  (6,  6,  1, '2023-04-28', 'delivered'),
  (7,  7,  7, '2023-05-10', 'shipped'),
  (8,  8,  2, '2023-06-01', 'delivered'),
  (9,  9,  1, '2023-06-18', 'delivered'),
  (10, 10, 7, '2023-07-03', 'pending'),
  (11, 1,  2, '2023-07-22', 'delivered'),
  (12, 2,  1, '2023-08-09', 'shipped'),
  (13, 11, 7, '2023-08-30', 'delivered'),
  (14, 12, 2, '2023-09-15', 'delivered'),
  (15, 3,  1, '2023-10-02', 'delivered'),
  (16, 4,  7, '2023-10-20', 'pending'),
  (17, 5,  2, '2023-11-05', 'delivered'),
  (18, 6,  1, '2023-11-25', 'delivered'),
  (19, 7,  7, '2023-12-10', 'cancelled'),
  (20, 8,  2, '2023-12-28', 'delivered');

-- ------------------------------------------------------------
--  ORDER ITEMS
-- ------------------------------------------------------------
INSERT INTO order_items VALUES
  (1,  1,  1,  1,  89.99),
  (2,  1,  4,  2,  39.99),
  (3,  2,  3,  1, 349.99),
  (4,  2,  12, 1,  34.99),
  (5,  3,  9,  2,  44.99),
  (6,  3,  10, 1,  39.99),
  (7,  4,  7,  1,  59.99),   -- cancelled order
  (8,  5,  5,  1,  79.99),
  (9,  5,  6,  2,  29.99),
  (10, 6,  13, 1,  59.99),
  (11, 6,  2,  1, 129.99),
  (12, 7,  8,  3,  19.99),
  (13, 7,  15, 1,  49.99),
  (14, 8,  11, 1, 499.99),
  (15, 9,  1,  2,  89.99),
  (16, 9,  4,  1,  39.99),
  (17, 10, 6,  1,  29.99),
  (18, 10, 14, 2,  24.99),
  (19, 11, 3,  1, 349.99),
  (20, 11, 2,  1, 129.99),
  (21, 12, 5,  2,  79.99),
  (22, 12, 8,  4,  19.99),
  (23, 13, 9,  1,  44.99),
  (24, 13, 10, 2,  39.99),
  (25, 14, 1,  1,  89.99),
  (26, 14, 13, 1,  59.99),
  (27, 15, 11, 1, 499.99),
  (28, 15, 12, 2,  34.99),
  (29, 16, 7,  2,  59.99),
  (30, 16, 15, 1,  49.99),
  (31, 17, 5,  1,  79.99),
  (32, 17, 6,  3,  29.99),
  (33, 18, 2,  1, 129.99),
  (34, 18, 4,  3,  39.99),
  (35, 19, 8,  2,  19.99),   -- cancelled order
  (36, 20, 3,  1, 349.99),
  (37, 20, 1,  1,  89.99);
