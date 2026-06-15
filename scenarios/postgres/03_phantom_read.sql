-- ============================================================
-- Phantom Read (PostgreSQL)
-- PostgreSQL's REPEATABLE READ prevents phantom reads (unlike
-- the SQL standard, which only requires this at SERIALIZABLE).
-- ============================================================

-- === SESSION A: Run first ===
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
BEGIN;

SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
-- Returns: 2 (Alice: 10000, Carol: 7500)

-- (Switch to Session B and let it run, then come back)

SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
-- PostgreSQL REPEATABLE READ: still 2 — phantom reads are blocked!
-- Standard SQL would allow 3 here. PostgreSQL exceeds the standard.

SELECT owner, balance FROM accounts WHERE balance > 7000;

COMMIT;

-- === SESSION B: Run while Session A is between its two SELECTs ===
BEGIN;
INSERT INTO accounts (owner, balance) VALUES ('Dave', 9000.00);
COMMIT;

-- Reset
DELETE FROM accounts WHERE owner = 'Dave';
