// run_all.js
// Usage:
//   node run_all.js               ← schema + seed + all queries
//   node run_all.js --queries     ← queries only (DB must already exist)
//
// Node v22+ required (built-in SQLite)

import { DatabaseSync } from "node:sqlite";
import { readFileSync, existsSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const read      = (rel) => readFileSync(join(__dirname, rel), "utf8");
const args      = process.argv.slice(2);
const queriesOnly = args.includes("--queries");

const DB_PATH = join(__dirname, "ecommerce.db");

// ── Named queries (title + SQL kept together, no fragile splitting) ──────────
const QUERIES = [
  {
    title: "Q1  | INNER JOIN — Full order receipt (customer, product, qty, line total)",
    sql: `
      SELECT o.order_id, o.order_date,
             c.first_name || ' ' || c.last_name   AS customer,
             p.name                                AS product,
             oi.quantity,
             oi.unit_price,
             ROUND(oi.quantity * oi.unit_price, 2) AS line_total
      FROM orders o
      JOIN customers   c  ON c.customer_id = o.customer_id
      JOIN order_items oi ON oi.order_id   = o.order_id
      JOIN products    p  ON p.product_id  = oi.product_id
      WHERE o.status != 'cancelled'
      ORDER BY o.order_date, o.order_id, p.name`
  },
  {
    title: "Q2  | LEFT JOIN — Customers who have NEVER placed an order",
    sql: `
      SELECT c.customer_id,
             c.first_name || ' ' || c.last_name AS customer,
             c.country, c.created_at
      FROM customers c
      LEFT JOIN orders o ON o.customer_id = c.customer_id
      WHERE o.order_id IS NULL
      ORDER BY c.created_at`
  },
  {
    title: "Q3  | MULTI-TABLE JOIN + GROUP BY — Revenue per product category (delivered only)",
    sql: `
      SELECT cat.name                                   AS category,
             COUNT(DISTINCT o.order_id)                 AS total_orders,
             SUM(oi.quantity)                           AS units_sold,
             ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
      FROM categories  cat
      JOIN products    p   ON p.category_id  = cat.category_id
      JOIN order_items oi  ON oi.product_id  = p.product_id
      JOIN orders      o   ON o.order_id     = oi.order_id
      WHERE o.status = 'delivered'
      GROUP BY cat.category_id, cat.name
      ORDER BY revenue DESC`
  },
  {
    title: "Q4  | GROUP BY + HAVING — High-value customers (lifetime spend > $300)",
    sql: `
      SELECT c.customer_id,
             c.first_name || ' ' || c.last_name        AS customer,
             c.country,
             COUNT(DISTINCT o.order_id)                 AS orders_placed,
             ROUND(SUM(oi.quantity * oi.unit_price), 2) AS lifetime_spend
      FROM customers   c
      JOIN orders      o   ON o.customer_id = c.customer_id
      JOIN order_items oi  ON oi.order_id   = o.order_id
      WHERE o.status != 'cancelled'
      GROUP BY c.customer_id, c.first_name, c.last_name, c.country
      HAVING SUM(oi.quantity * oi.unit_price) > 300
      ORDER BY lifetime_spend DESC`
  },
  {
    title: "Q5  | GROUP BY + HAVING — Sales reps with more than 4 delivered orders",
    sql: `
      SELECT e.employee_id,
             e.first_name || ' ' || e.last_name        AS sales_rep,
             d.name                                     AS department,
             COUNT(o.order_id)                          AS delivered_orders,
             ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_sold
      FROM employees   e
      JOIN departments d   ON d.department_id = e.department_id
      JOIN orders      o   ON o.employee_id   = e.employee_id
      JOIN order_items oi  ON oi.order_id     = o.order_id
      WHERE o.status = 'delivered'
      GROUP BY e.employee_id, e.first_name, e.last_name, d.name
      HAVING COUNT(o.order_id) > 4
      ORDER BY delivered_orders DESC`
  },
  {
    title: "Q6  | SUBQUERY in WHERE — Products never ordered",
    sql: `
      SELECT p.product_id, p.name AS product,
             cat.name AS category, p.price, p.stock
      FROM products   p
      JOIN categories cat ON cat.category_id = p.category_id
      WHERE p.product_id NOT IN (
          SELECT DISTINCT product_id FROM order_items
      )
      ORDER BY cat.name, p.name`
  },
  {
    title: "Q7  | SUBQUERY in FROM (derived table) — Monthly revenue summary 2023",
    sql: `
      SELECT month_data.order_month,
             month_data.num_orders,
             ROUND(month_data.monthly_revenue, 2) AS monthly_revenue
      FROM (
          SELECT STRFTIME('%Y-%m', o.order_date)    AS order_month,
                 COUNT(DISTINCT o.order_id)          AS num_orders,
                 SUM(oi.quantity * oi.unit_price)    AS monthly_revenue
          FROM orders      o
          JOIN order_items oi ON oi.order_id = o.order_id
          WHERE o.status != 'cancelled'
            AND STRFTIME('%Y', o.order_date) = '2023'
          GROUP BY order_month
      ) AS month_data
      ORDER BY month_data.order_month`
  },
  {
    title: "Q8  | CORRELATED SUBQUERY — Each product's price vs its category average",
    sql: `
      SELECT p.product_id, p.name AS product, cat.name AS category, p.price,
             ROUND((SELECT AVG(p2.price) FROM products p2
                    WHERE p2.category_id = p.category_id), 2) AS category_avg_price,
             ROUND(p.price - (SELECT AVG(p2.price) FROM products p2
                              WHERE p2.category_id = p.category_id), 2) AS diff_from_avg
      FROM products   p
      JOIN categories cat ON cat.category_id = p.category_id
      ORDER BY cat.name, diff_from_avg DESC`
  },
  {
    title: "Q9  | WINDOW FUNCTION RANK() OVER (PARTITION BY) — Customer spend rank by country",
    sql: `
      SELECT country, customer, lifetime_spend,
             RANK() OVER (
                 PARTITION BY country
                 ORDER BY lifetime_spend DESC
             ) AS country_rank
      FROM (
          SELECT c.country,
                 c.first_name || ' ' || c.last_name        AS customer,
                 ROUND(SUM(oi.quantity * oi.unit_price), 2) AS lifetime_spend
          FROM customers   c
          JOIN orders      o   ON o.customer_id = c.customer_id
          JOIN order_items oi  ON oi.order_id   = o.order_id
          WHERE o.status != 'cancelled'
          GROUP BY c.customer_id, c.country, c.first_name, c.last_name
      ) AS customer_spend
      ORDER BY country, country_rank`
  },
  {
    title: "Q10 | WINDOW FUNCTION LAG() + Running SUM() — Month-over-month revenue change",
    sql: `
      SELECT order_month, monthly_revenue,
             ROUND(SUM(monthly_revenue) OVER (
                 ORDER BY order_month
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
             ), 2) AS running_total,
             LAG(monthly_revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
             ROUND(monthly_revenue
                 - LAG(monthly_revenue) OVER (ORDER BY order_month), 2) AS mom_change
      FROM (
          SELECT STRFTIME('%Y-%m', o.order_date)        AS order_month,
                 ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_revenue
          FROM orders      o
          JOIN order_items oi ON oi.order_id = o.order_id
          WHERE o.status != 'cancelled'
          GROUP BY order_month
      ) AS monthly
      ORDER BY order_month`
  },
  {
    title: "Q11 | WINDOW FUNCTION NTILE(4) — Product price quartiles",
    sql: `
      SELECT p.name AS product, cat.name AS category, p.price,
             NTILE(4) OVER (ORDER BY p.price) AS price_quartile
      FROM products   p
      JOIN categories cat ON cat.category_id = p.category_id
      ORDER BY price_quartile, p.price`
  },
  {
    title: "Q12 | CTE (WITH clause) — Top-selling product per category",
    sql: `
      WITH product_sales AS (
          SELECT p.product_id, p.name AS product, p.category_id,
                 SUM(oi.quantity)                           AS units_sold,
                 ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
          FROM products    p
          JOIN order_items oi ON oi.product_id = p.product_id
          JOIN orders      o  ON o.order_id    = oi.order_id
          WHERE o.status != 'cancelled'
          GROUP BY p.product_id, p.name, p.category_id
      ),
      ranked_products AS (
          SELECT ps.*, cat.name AS category,
                 RANK() OVER (
                     PARTITION BY ps.category_id
                     ORDER BY ps.revenue DESC
                 ) AS category_rank
          FROM product_sales ps
          JOIN categories cat ON cat.category_id = ps.category_id
      )
      SELECT category, product, units_sold, revenue
      FROM ranked_products
      WHERE category_rank = 1
      ORDER BY revenue DESC`
  }
];

// ── Main ─────────────────────────────────────────────────────────────────────
if (queriesOnly && !existsSync(DB_PATH)) {
  console.error("❌  ecommerce.db not found. Run without --queries first to create it.");
  process.exit(1);
}

const db = new DatabaseSync(DB_PATH);

if (!queriesOnly) {
  console.log("📐 Creating schema...");
  db.exec(read("schema/schema.sql"));
  console.log("   ✓ Done\n");

  console.log("🌱 Seeding data...");
  db.exec(read("seed/seed.sql"));
  console.log("   ✓ Done\n");
}

console.log("🔍 Running queries...");
console.log("═".repeat(70));

let passed = 0, failed = 0;

for (const { title, sql } of QUERIES) {
  console.log(`\n▶  ${title}`);
  try {
    const rows = db.prepare(sql.trim()).all();
    if (rows.length === 0) {
      console.log("   (no rows returned — this is expected for some queries)");
    } else {
      console.table(rows);
    }
    passed++;
  } catch (err) {
    console.error(`   ✗ ERROR: ${err.message}`);
    failed++;
  }
}

db.close();
console.log("\n" + "═".repeat(70));
console.log(`✅  Queries done — ${passed} passed, ${failed} failed.`);
if (!queriesOnly) console.log("💾  Database saved to ecommerce.db");