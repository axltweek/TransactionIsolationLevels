-- ============================================================
-- Lost Update -- FIX via REPEATABLE READ (PostgreSQL)   |   Session B = CREATOR
-- ============================================================
-- The UPDATE targets a row Session A committed after this transaction's
-- snapshot, so it raises a serialization failure (40001). We CATCH it in a
-- PL/pgSQL block -- the realistic "retry on serialization failure" pattern --
-- so the transaction ends cleanly instead of leaving the connection stuck in
-- an aborted state (which would make every later query fail with 25P02).
-- ============================================================

ROLLBACK;   -- clear any aborted/leftover transaction from a previous run (harmless if none)
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;

SELECT balance FROM accounts WHERE owner = 'Alice';   -- -> 10000.00 (snapshot, before A commits)
SELECT pg_sleep(5);

DO $$
BEGIN
    UPDATE accounts SET balance = balance + 200 WHERE owner = 'Alice';
EXCEPTION WHEN serialization_failure THEN
    RAISE NOTICE 'Caught 40001 (could not serialize access) -- a real app would RETRY here.';
END $$;

COMMIT;   -- reachable: the error was caught, so the transaction is not poisoned

SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- -> 10500: A's write is kept and B's UPDATE was rejected (the 40001 was caught above).
--    The RAISE NOTICE confirms the catch in the server log.

UPDATE accounts SET balance = 10000.00 WHERE owner = 'Alice';   -- self-reset
