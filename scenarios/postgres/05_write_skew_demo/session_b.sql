-- ============================================================
-- Write Skew -- DEMO (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

SELECT pg_sleep(1);
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT COUNT(*) FROM on_call WHERE shift_date = CURRENT_DATE AND is_active = TRUE;
-- -> 2   also sees the invariant holding
SELECT pg_sleep(5);
UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Jones' AND shift_date = CURRENT_DATE;
COMMIT;
SELECT doctor_name, is_active FROM on_call WHERE shift_date = CURRENT_DATE;
-- BOTH are now FALSE -- invariant VIOLATED (write skew).
SELECT pg_sleep(1);
UPDATE on_call SET is_active = TRUE WHERE shift_date = CURRENT_DATE;   -- self-reset
