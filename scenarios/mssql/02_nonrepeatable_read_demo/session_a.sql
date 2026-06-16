-- ============================================================
-- Non-Repeatable Read -- DEMO (SQL Server)  |  Session A = OBSERVER
-- ============================================================
-- Under READ COMMITTED, a value read twice in one transaction can
-- change if another transaction commits in between.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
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
