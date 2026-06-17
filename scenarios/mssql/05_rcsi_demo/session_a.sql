-- ============================================================
-- RCSI -- DEMO (SQL Server)   |   Session A = WRITER (holds the lock)
-- ============================================================
-- PREREQUISITE: run 00_enable_rcsi.sql once first.
-- Roles are flipped vs the other scenarios on purpose: RCSI is about the
-- READER not being blocked, so the writer must hold its lock FIRST. Session A
-- leads (takes an uncommitted write and holds it); Session B reads during the
-- hold and returns instantly.
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--   3. Run all of Session A first (it holds for 10s), then run Session B.
-- ============================================================

USE isolation_demo;
GO

BEGIN TRANSACTION;
    UPDATE accounts SET balance = balance + 1000 WHERE owner = 'Carol';  -- uncommitted 7500 -> 8500
    -- Holds an exclusive lock for 10s. With RCSI on, Session B's read is NOT blocked by it.
    WAITFOR DELAY '00:00:10';
COMMIT;
WAITFOR DELAY '00:00:02';
UPDATE accounts SET balance = 7500.00 WHERE owner = 'Carol';   -- self-reset
