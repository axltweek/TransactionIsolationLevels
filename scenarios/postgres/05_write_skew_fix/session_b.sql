-- ============================================================
-- Write Skew -- FIX (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

ROLLBACK;   -- clear any aborted/leftover transaction from a previous run (harmless if none)
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT COUNT(*) FROM on_call WHERE is_active = TRUE;   -- -> 2, also sees the invariant holding
SELECT pg_sleep(5);

DO $$
BEGIN
    UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Jones';
EXCEPTION WHEN serialization_failure THEN
    RAISE NOTICE 'Caught 40001 (write skew prevented) -- a real app would RETRY here.';
END $$;

COMMIT;   -- reachable: the error (if this session was the victim) was caught

SELECT doctor_name, is_active FROM on_call ORDER BY id; -- expected result: Dr. Smith is innactive
SELECT pg_sleep(1);
UPDATE on_call SET is_active = TRUE;   -- self-reset
