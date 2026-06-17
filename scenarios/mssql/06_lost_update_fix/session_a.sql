-- ============================================================
-- Lost Update -- FIX (SQL Server)   |   Session A = OBSERVER
-- ============================================================
-- WITH (UPDLOCK) takes an UPDATE lock on the read row and holds it to commit.
-- UPDLOCKs are mutually exclusive, so the second session must wait and then
-- re-read the committed value -- no lost update. (SQL Server's analog of
-- PostgreSQL's SELECT ... FOR UPDATE.)
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

USE isolation_demo;
GO

BEGIN TRANSACTION;
    SELECT balance FROM accounts WITH (UPDLOCK) WHERE owner = 'Alice';   -- -> 10000.00 (U lock held)
    WAITFOR DELAY '00:00:05';
    UPDATE accounts SET balance = balance + 500 WHERE owner = 'Alice';   -- 10500
COMMIT;   -- releases the update lock
