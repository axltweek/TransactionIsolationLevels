-- ============================================================
-- Lost Update -- FIX (SQL Server)   |   Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

BEGIN TRANSACTION;
    SELECT balance FROM accounts WITH (UPDLOCK) WHERE owner = 'Alice';
    -- (Blocks: Session A holds an UPDLOCK. Proceeds after A commits, then reads 10500.)
    UPDATE accounts SET balance = balance + 200 WHERE owner = 'Alice';   -- 10500 + 200 = 10700
COMMIT;
SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- -> 10700: no lost update.
UPDATE accounts SET balance = 10000.00 WHERE owner = 'Alice';   -- self-reset
