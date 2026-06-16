-- ============================================================
-- Lost Update -- DEMO (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

SELECT pg_sleep(1);
BEGIN;
SELECT balance FROM accounts WHERE owner = 'Alice';
-- -> 10000.00  (also reads the original, then computes "+ 200")
SELECT pg_sleep(5);
UPDATE accounts SET balance = 10000 + 200 WHERE owner = 'Alice';   -- writes 10200, overwriting A's 10500
COMMIT;
SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- -> 10200  <-- A's +500 was LOST. Expected 10700 (500 + 200).
SELECT pg_sleep(1);
UPDATE accounts SET balance = 10000.00 WHERE owner = 'Alice';   -- self-reset
