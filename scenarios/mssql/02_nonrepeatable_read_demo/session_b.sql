-- ============================================================
-- Non-Repeatable Read -- DEMO (SQL Server)  |  Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

WAITFOR DELAY '00:00:01';   -- let Session A's first read happen
BEGIN TRANSACTION;
    UPDATE products SET price = 899.99 WHERE name = 'Laptop Pro';
COMMIT;
-- Flash-sale price committed. Wait for A's second read, then reset:
WAITFOR DELAY '00:00:05';
UPDATE products SET price = 1299.99 WHERE name = 'Laptop Pro';   -- self-reset
