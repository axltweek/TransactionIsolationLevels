-- ============================================================
-- Write Skew -- FIX (SQL Server)   |   Session B = CREATOR
-- ============================================================

USE isolation_demo;
GO

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SET DEADLOCK_PRIORITY LOW;   -- make THIS session the deterministic deadlock victim
BEGIN TRANSACTION;
    SELECT COUNT(*) FROM on_call WHERE is_active = 1;   -- -> 2 (holds a key-range lock over the predicate)
    WAITFOR DELAY '00:00:05';
    UPDATE on_call SET is_active = 0 WHERE doctor_name = 'Dr. Jones';
COMMIT;
-- The two UPDATEs each need a row the other's range lock covers -> deadlock.
-- This session has the LOW deadlock priority, so SQL Server always picks it as
-- the victim and fails it with Msg 1205 (rerun to retry). Session A survives and
-- keeps one doctor on call -- the write skew is prevented. (PostgreSQL aborts the
-- equivalent session with serialization failure 40001 instead.)
SELECT doctor_name, is_active FROM on_call;
UPDATE on_call SET is_active = 1;   -- self-reset (Session A also resets, so the survivor always restores)
