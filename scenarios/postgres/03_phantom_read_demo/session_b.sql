-- ============================================================
-- Phantom Read -- DEMO (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

SELECT pg_sleep(1);
BEGIN;
INSERT INTO accounts (owner, balance) VALUES ('Dave', 9000.00);
COMMIT;
SELECT pg_sleep(5);
DELETE FROM accounts WHERE owner = 'Dave';   -- self-reset
