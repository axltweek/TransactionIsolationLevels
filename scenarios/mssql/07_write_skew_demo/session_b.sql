-- ============================================================
-- Write Skew -- DEMO (SQL Server)   |   Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
    SELECT COUNT(*) FROM on_call WHERE is_active = 1;   -- -> 2, also sees the invariant holding
    WAITFOR DELAY '00:00:05';
    UPDATE on_call SET is_active = 0 WHERE doctor_name = 'Dr. Jones';
COMMIT;
SELECT doctor_name, is_active FROM on_call;
-- BOTH are now 0 -- invariant VIOLATED (write skew).
UPDATE on_call SET is_active = 1;   -- self-reset
