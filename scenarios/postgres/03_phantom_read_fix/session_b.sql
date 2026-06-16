-- ============================================================
-- Phantom Read -- FIX (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

SELECT pg_sleep(1);
BEGIN;
INSERT INTO accounts (owner, balance) VALUES ('Dave', 9000.00);
COMMIT;   -- commits fine; Session A's snapshot simply does not see it
SELECT pg_sleep(5);
DELETE FROM accounts WHERE owner = 'Dave';   -- self-reset
