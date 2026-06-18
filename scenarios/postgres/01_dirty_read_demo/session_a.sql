-- ============================================================
-- Dirty Read -- DEMO (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- PostgreSQL does NOT support dirty reads: even READ UNCOMMITTED behaves as
-- READ COMMITTED, so this reader never sees Session B's uncommitted value.
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

BEGIN;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;   -- treated as READ COMMITTED
SELECT pg_sleep(5);
SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- -> 10000.00 (committed). A dirty-read-capable DB would show 2000.00.
COMMIT;
