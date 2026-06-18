-- ============================================================
-- Lost Update -- DEMO (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- Read-modify-write race: both sessions read the same value, compute
-- independently, and write back. One write is silently lost.
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

BEGIN;   -- READ COMMITTED (default)
SELECT balance FROM accounts WHERE owner = 'Alice';   -- -> 10000.00 (then compute +500)
SELECT pg_sleep(5);
-- 10000 = the value the SELECT returned to the app (a bound parameter in real code).
-- The app computes 10000 + 500 in memory and writes that absolute total back.
UPDATE accounts SET balance = 10000 + 500 WHERE owner = 'Alice';   -- writes 10500
COMMIT;
