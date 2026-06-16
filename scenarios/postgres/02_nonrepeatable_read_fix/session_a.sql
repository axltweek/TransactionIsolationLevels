-- ============================================================
-- Non-Repeatable Read -- FIX (PostgreSQL)   |  Session A = OBSERVER
-- ============================================================
-- REPEATABLE READ takes the snapshot once, at transaction start, so
-- every read in the transaction sees the same data.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT price FROM products WHERE name = 'Laptop Pro';
-- -> 1299.99
SELECT pg_sleep(5);
SELECT price FROM products WHERE name = 'Laptop Pro';
-- -> 1299.99   <-- unchanged: the snapshot is locked in.
COMMIT;
