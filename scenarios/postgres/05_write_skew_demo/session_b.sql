-- ============================================================
-- Write Skew -- DEMO (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT COUNT(*) FROM on_call WHERE is_active = TRUE;   -- -> 2, also sees the invariant holding
SELECT pg_sleep(5);
UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Jones';
COMMIT;
SELECT doctor_name, is_active FROM on_call;   -- BOTH false: invariant VIOLATED (write skew)
UPDATE on_call SET is_active = TRUE;          -- self-reset
