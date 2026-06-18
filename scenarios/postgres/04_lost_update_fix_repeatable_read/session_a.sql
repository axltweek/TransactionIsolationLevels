-- ============================================================
-- Lost Update -- FIX via REPEATABLE READ (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- No locking clause. At REPEATABLE READ Postgres uses first-updater-wins: if
-- another transaction modifies and commits this row after your snapshot, your
-- UPDATE fails with a serialization error (40001). The lost update is prevented
-- by aborting the loser (optimistic) -- the app retries. (SQL Server's
-- REPEATABLE READ does NOT prevent this; it deadlocks instead.)
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

ROLLBACK;   -- clear any aborted/leftover transaction from a previous run (harmless if none)
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT balance FROM accounts WHERE owner = 'Alice';   -- -> 10000.00 (transaction snapshot)
SELECT pg_sleep(5);

DO $$
BEGIN
    UPDATE accounts SET balance = balance + 500 WHERE owner = 'Alice';   -- 10500 (this session usually commits first, wins)
EXCEPTION WHEN serialization_failure THEN
    RAISE NOTICE 'Caught 40001 (could not serialize access) -- a real app would RETRY here.';
END $$;

COMMIT;   -- reachable: any serialization failure was caught, so the transaction is not poisoned
