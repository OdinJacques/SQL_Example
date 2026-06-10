# SQL Sample Database — E-Commerce

A fully self-contained SQL playground built on a realistic e-commerce schema.  
Seed data + 12 analytical queries covering every major SQL technique.

---

## Schema

```
departments ──< employees ──< orders ──< order_items >── products >── categories
                              │
                         customers ──<
```

| Table | Rows | Description |
|-------|------|-------------|
| `departments` | 4 | Org units (Sales, Eng, Marketing, Support) |
| `employees` | 8 | Staff with salary & department |
| `customers` | 12 | Shoppers from 10 countries |
| `categories` | 5 | Product groups |
| `products` | 15 | Items with price & stock |
| `orders` | 20 | Transactions with status |
| `order_items` | 37 | Line items per order |

---

## File Layout

```
SQL_NEW/
├── queries/
│   └── queries.sql       ← 12 analytical queries
├── schema/
│   └── schema.sql        ← CREATE TABLE statements
├── seed/
│   └── seed.sql          ← INSERT mock data
├── ecommerce.db          ← generated on first run
├── run_all.js            ← Node.js runner (recommended)
├── run_all.sql           ← raw SQLite runner
└── README.md
```

---

## Queries at a Glance

| # | Technique | Description |
|---|-----------|-------------|
| Q1 | `INNER JOIN` | Full order receipt with line totals |
| Q2 | `LEFT JOIN` | Customers with no orders |
| Q3 | Multi-table `JOIN` + `GROUP BY` | Revenue by product category |
| Q4 | `GROUP BY` + `HAVING` | High-value customers (spend > $300) |
| Q5 | `GROUP BY` + `HAVING` | Sales reps with 4+ delivered orders |
| Q6 | Subquery in `WHERE` | Products never ordered |
| Q7 | Subquery in `FROM` (derived table) | Monthly revenue summary |
| Q8 | Correlated subquery | Price vs category average |
| Q9 | `RANK() OVER (PARTITION BY)` | Customer spend rank by country |
| Q10 | `LAG()` + running `SUM()` | Month-over-month revenue change |
| Q11 | `NTILE(4)` | Product price quartiles |
| Q12 | **CTE** (`WITH`) | Top-selling product per category |

> **Q2 and Q6 return empty tables** — this is expected. All customers in the seed data have at least one order, and all products appear in at least one order. They would return rows with real gaps in the data.

---

## How to Run

### Node.js (recommended — no installs needed)

Requires **Node v22+**. Uses Node's built-in SQLite, no `npm install` required.

```bash
# Full run: creates the DB, seeds data, runs all 12 queries
node run_all.js

# Queries only: skips schema + seed (DB must already exist)
node run_all.js --queries
```

Each query prints its title and technique before the results table, e.g.:

```
▶  Q1  | INNER JOIN — Full order receipt (customer, product, qty, line total)
▶  Q9  | WINDOW FUNCTION RANK() OVER (PARTITION BY) — Customer spend rank by country
```

> You may see `ExperimentalWarning: SQLite is an experimental feature` — this is harmless, all queries still run fine.

---

### SQLite CLI (alternative)

Requires [sqlite3](https://sqlite.org/download.html) installed on your machine.

```bash
# Run everything at once
sqlite3 ecommerce.db < run_all.sql

# Interactive session
sqlite3 ecommerce.db
sqlite> .read schema/schema.sql
sqlite> .read seed/seed.sql
sqlite> .read queries/queries.sql
```

---

### PostgreSQL (alternative)

Minor adaptations needed in the `.sql` files:
- Replace `STRFTIME('%Y-%m', date)` → `TO_CHAR(date, 'YYYY-MM')`
- Replace `INTEGER PRIMARY KEY` → `SERIAL PRIMARY KEY` (optional)
- Remove `.read` directives; use `\i file.sql` in `psql` instead

```bash
psql -U postgres -d your_db -f schema/schema.sql
psql -U postgres -d your_db -f seed/seed.sql
psql -U postgres -d your_db -f queries/queries.sql
```

---

## Tips

- All monetary values are `NUMERIC(10,2)` — safe for financial math.
- Cancelled orders are excluded from revenue queries via `WHERE status != 'cancelled'`.
- `order_items.unit_price` stores the price **at time of sale**, not the current product price — a realistic snapshot pattern.
- To reset the database, delete `ecommerce.db` and run `node run_all.js` again.