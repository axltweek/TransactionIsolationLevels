-- ============================================================
-- Non-Repeatable Read -- DEMO (SQL Server)  |  Session A = OBSERVER
-- ============================================================
-- Under READ COMMITTED, a value read twice in one transaction can
-- change if another transaction commits in between.
-- HOW TO RUN
--   1. Open this file on the "SQL Server -- Session A" connection.
--   2. Open session_b.sql on the "SQL Server -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
    SELECT price FROM products WHERE name = 'Laptop Pro';
    -- -> 1299.99   (first read)
    WAITFOR DELAY '00:00:05';   -- hold open; Session B commits during this window
    SELECT price FROM products WHERE name = 'Laptop Pro';
    -- -> 899.99    <-- changed! Same row, same transaction: non-repeatable read.
COMMIT;
