-- ============================================================
-- Non-Repeatable Read -- FIX (SQL Server)   |  Session A = OBSERVER
-- ============================================================
-- REPEATABLE READ holds shared locks until commit, so no one can
-- change a row you have already read.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
BEGIN TRANSACTION;
    SELECT price FROM products WHERE name = 'Laptop Pro';
    -- -> 1299.99
    WAITFOR DELAY '00:00:05';   -- shared lock held the whole time
    SELECT price FROM products WHERE name = 'Laptop Pro';
    -- -> 1299.99   <-- unchanged: non-repeatable read prevented.
COMMIT;   -- releases the lock; Session B's blocked UPDATE now proceeds
