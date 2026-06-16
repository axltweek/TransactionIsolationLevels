-- ============================================================
-- Non-Repeatable Read -- DEMO (PostgreSQL)  |  Session B = CREATOR
-- ============================================================

SELECT pg_sleep(1);   -- let Session A's first read happen
BEGIN;
UPDATE products SET price = 899.99 WHERE name = 'Laptop Pro';
COMMIT;
SELECT pg_sleep(5);
UPDATE products SET price = 1299.99 WHERE name = 'Laptop Pro';   -- self-reset
