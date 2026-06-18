-- ============================================================
-- Dirty Read -- DEMO (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

BEGIN;
UPDATE accounts SET balance = balance - 8000 WHERE owner = 'Alice';   -- uncommitted: 2000
SELECT pg_sleep(10);   -- hold the uncommitted value while Session A reads
ROLLBACK;             -- Alice back to 10000; nothing committed (also the reset)
