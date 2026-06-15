-- ============================================================
-- Phantom Read (SQL Server)
-- Unlike PostgreSQL, SQL Server's REPEATABLE READ holds row locks
-- but does NOT prevent new rows matching a predicate from appearing.
-- SERIALIZABLE uses range locks to close this gap.
-- ============================================================

USE isolation_demo;

-- === SESSION A: Run first ===
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
BEGIN TRANSACTION;

SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
-- Returns: 2 (Alice: 10000, Carol: 7500)

-- (Switch to Session B and let it run, then come back)

SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
-- At REPEATABLE READ: returns 3 — phantom read occurs!
--   SQL Server holds locks on rows it already read, but
--   new rows inserted by Session B are not covered.
-- At SERIALIZABLE: still 2 — range locks block Session B's INSERT.

SELECT owner, balance FROM accounts WHERE balance > 7000;

COMMIT;

-- === SESSION B: Run while Session A is between its two SELECTs ===
BEGIN TRANSACTION;
INSERT INTO accounts (owner, balance) VALUES ('Dave', 9000.00);
COMMIT;
-- At REPEATABLE READ: INSERT succeeds immediately.
-- At SERIALIZABLE:    INSERT blocks until Session A commits.

-- Reset
DELETE FROM accounts WHERE owner = 'Dave';
