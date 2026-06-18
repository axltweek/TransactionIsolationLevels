-- ============================================================
-- Non-Repeatable Read -- DEMO (PostgreSQL)  |  Session B = CREATOR
-- ============================================================

BEGIN;
UPDATE products SET price = 899.99 WHERE name = 'Laptop Pro';
COMMIT;
SELECT pg_sleep(10);
UPDATE products SET price = 1299.99 WHERE name = 'Laptop Pro';   -- self-reset
