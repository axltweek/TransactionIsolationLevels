-- ============================================================
-- Read Committed Snapshot Isolation (RCSI) — SQL Server
-- A database-level setting that changes how READ COMMITTED works:
-- instead of shared locks, it uses row versions stored in tempdb.
-- Readers see the last committed version; no shared locks taken.
-- Recommended default for most OLTP workloads on SQL Server.
-- ============================================================

USE master;
GO

-- Enable RCSI (requires exclusive access — kicks existing connections)
ALTER DATABASE isolation_demo SET READ_COMMITTED_SNAPSHOT ON WITH ROLLBACK IMMEDIATE;
GO

USE isolation_demo;
GO

-- Verify
SELECT name, is_read_committed_snapshot_on
FROM sys.databases
WHERE name = 'isolation_demo';
-- is_read_committed_snapshot_on = 1 ✓

-- ----
-- With RCSI on, READ COMMITTED (the default) uses row versioning.
-- No application code changes needed — just reconnect.

-- === SESSION A: Long-running read ===
BEGIN TRANSACTION;
SELECT owner, balance FROM accounts;
-- Returns committed values. No shared locks held on any row.

-- (Switch to Session B — it will NOT block)

SELECT owner, balance FROM accounts WHERE owner = 'Carol';
-- Returns Carol's row as of this statement's start — consistent snapshot.

COMMIT;

-- === SESSION B: Write while Session A reads ===
BEGIN TRANSACTION;
UPDATE accounts SET balance = balance + 1000 WHERE owner = 'Carol';
COMMIT;
-- Without RCSI: would wait for Session A's shared lock to release.
-- With RCSI:    completes immediately. Zero deadlock risk from readers.

-- ----
-- Disable RCSI to reset for other demos:
-- ALTER DATABASE isolation_demo SET READ_COMMITTED_SNAPSHOT OFF WITH ROLLBACK IMMEDIATE;
