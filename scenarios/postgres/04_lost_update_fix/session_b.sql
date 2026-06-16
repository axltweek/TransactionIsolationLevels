-- ============================================================
-- Lost Update -- FIX (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

SELECT pg_sleep(1);
BEGIN;
SELECT balance FROM accounts WHERE owner = 'Alice' FOR UPDATE;
-- (Blocks until Session A commits, THEN reads the fresh 10500)
SELECT pg_sleep(1);
UPDATE accounts SET balance = balance + 200 WHERE owner = 'Alice';   -- 10500 + 200 = 10700
COMMIT;
SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- -> 10700  <-- no lost update.
SELECT pg_sleep(1);
UPDATE accounts SET balance = 10000.00 WHERE owner = 'Alice';   -- self-reset
