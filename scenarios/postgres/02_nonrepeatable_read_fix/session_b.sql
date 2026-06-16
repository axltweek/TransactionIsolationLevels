-- ============================================================
-- Non-Repeatable Read -- FIX (PostgreSQL)   |  Session B = CREATOR
-- ============================================================

SELECT pg_sleep(1);
BEGIN;
UPDATE products SET price = 899.99 WHERE name = 'Laptop Pro';
COMMIT;   -- commits immediately; in PostgreSQL writers never block readers
SELECT pg_sleep(5);
UPDATE products SET price = 1299.99 WHERE name = 'Laptop Pro';   -- self-reset
