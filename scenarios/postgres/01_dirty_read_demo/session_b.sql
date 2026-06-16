-- ============================================================
-- Dirty Read -- DEMO (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

BEGIN;
UPDATE accounts SET balance = balance - 8000 WHERE owner = 'Alice';
-- Alice's in-flight balance is 2000.00 -- NOT committed.
SELECT pg_sleep(5);   -- hold the uncommitted value while Session A reads
ROLLBACK;
-- Alice back to 10000.00; nothing was ever committed (this is also the reset).
