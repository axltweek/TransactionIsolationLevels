-- ============================================================
-- Phantom Read -- DEMO (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

BEGIN;
INSERT INTO accounts (owner, balance) VALUES ('Dave', 9000.00);
COMMIT;
SELECT pg_sleep(10);
DELETE FROM accounts WHERE owner = 'Dave';   -- self-reset
