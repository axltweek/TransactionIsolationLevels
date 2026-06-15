-- ============================================================
-- Dirty Read Demo (SQL Server)
-- Unlike PostgreSQL, SQL Server actually supports dirty reads
-- at READ UNCOMMITTED / WITH (NOLOCK).
-- ============================================================

USE isolation_demo;

-- === SESSION A: Run first ===
BEGIN TRANSACTION;
UPDATE accounts SET balance = balance - 8000 WHERE owner = 'Alice';
-- Do NOT commit. Alice's in-flight balance is 2000.
-- Switch to Session B.

-- === SESSION B: Run while Session A is open ===
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN TRANSACTION;
SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- Returns 2000.00 — a dirty read! This data may never be committed.
COMMIT;

-- Or use the table hint (per-statement, overrides session isolation level):
SELECT owner, balance FROM accounts WITH (NOLOCK) WHERE owner = 'Alice';
-- Same dirty read — no BEGIN TRANSACTION required.

-- === SESSION A: Roll back ===
ROLLBACK;
-- Alice is back to 10000.00, but Session B already "acted" on 2000.

-- Verify
SELECT owner, balance FROM accounts;
