-- ============================================================
-- Non-Repeatable Read -- FIX (SQL Server)   |  Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

WAITFOR DELAY '00:00:01';
BEGIN TRANSACTION;
    UPDATE products SET price = 899.99 WHERE name = 'Laptop Pro';
    -- (Blocks: Session A holds a shared lock under REPEATABLE READ.
    --  Proceeds only after Session A commits, ~5s.)
COMMIT;
UPDATE products SET price = 1299.99 WHERE name = 'Laptop Pro';   -- self-reset
