-- ============================================================
--  RUN ALL  |  Execute schema → seeds → queries in order
--  Usage (SQLite):  sqlite3 ecommerce.db < run_all.sql
-- ============================================================

.read schema/schema.sql
.read seeds/seed.sql
.read queries/queries.sql
