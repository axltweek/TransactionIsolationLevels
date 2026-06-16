-- ============================================================
-- Write Skew -- FIX (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

SELECT pg_sleep(1);
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT COUNT(*) FROM on_call WHERE shift_date = CURRENT_DATE AND is_active = TRUE;
-- -> 2
SELECT pg_sleep(5);
UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Jones' AND shift_date = CURRENT_DATE;
COMMIT;
-- One of the two SERIALIZABLE transactions fails (usually this one):
--   ERROR: could not serialize access due to read/write dependencies among transactions
-- SSI detected the cycle and aborted it. The app's job is to retry.
SELECT pg_sleep(1);
UPDATE on_call SET is_active = TRUE WHERE shift_date = CURRENT_DATE;   -- self-reset
