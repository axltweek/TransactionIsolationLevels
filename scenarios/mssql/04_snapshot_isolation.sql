-- ============================================================
-- Snapshot Isolation (SQL Server)
-- Transaction-level snapshot: each transaction sees the database
-- as it was at the moment the transaction started. No shared locks.
-- Writers don't block readers; readers don't block writers.
-- Update conflicts are detected at commit time.
-- ============================================================

USE isolation_demo;

-- One-time setup: enable Snapshot Isolation on the database
ALTER DATABASE isolation_demo SET ALLOW_SNAPSHOT_ISOLATION ON;
GO

-- === SESSION A: Start a snapshot transaction ===
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN TRANSACTION;

SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- Returns: 10000.00 (committed value at transaction start)

-- (Switch to Session B and let it commit, then come back)

SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- STILL returns 10000.00 — Session A sees its own consistent snapshot.
-- Session B's committed update is invisible until this transaction ends.

COMMIT;

-- === SESSION B: Commit an update while Session A is running ===
BEGIN TRANSACTION;
UPDATE accounts SET balance = balance - 3000 WHERE owner = 'Alice';
COMMIT;
-- Succeeds immediately — no reader is blocking it.

-- Reset
UPDATE accounts SET balance = 10000.00 WHERE owner = 'Alice';

-- ----
-- Update conflict demo:
-- Two SNAPSHOT transactions updating the same row — the second one loses.

SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

-- Session A:
BEGIN TRANSACTION;
UPDATE accounts SET balance = balance + 500 WHERE owner = 'Bob';
-- (don't commit yet — switch to Session B)

-- Session B:
BEGIN TRANSACTION;
UPDATE accounts SET balance = balance + 200 WHERE owner = 'Bob';
-- Blocks until Session A commits, then:
-- ERROR: Snapshot isolation transaction aborted due to update conflict.

COMMIT; -- Session A commits first; Session B must retry.
