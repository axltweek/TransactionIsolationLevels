-- ============================================================
-- Non-Repeatable Read -- FIX (PostgreSQL)   |  Session B = CREATOR
-- ============================================================

BEGIN;
UPDATE products SET price = 899.99 WHERE name = 'Laptop Pro';
COMMIT;   -- commits immediately; PostgreSQL writers never block readers
SELECT pg_sleep(10);
UPDATE products SET price = 1299.99 WHERE name = 'Laptop Pro';   -- self-reset
