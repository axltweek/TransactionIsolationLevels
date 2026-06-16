-- ============================================================
-- Phantom Read -- FIX (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- PostgreSQL's REPEATABLE READ also prevents phantoms -- the SQL
-- standard only requires this at SERIALIZABLE. The new row stays
-- invisible because it post-dates the transaction's snapshot.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
-- -> 2
SELECT pg_sleep(5);
SELECT COUNT(*) AS high_balance_count FROM accounts WHERE balance > 7000;
-- -> 2   <-- still 2: phantom prevented (PostgreSQL exceeds the standard).
COMMIT;
