-- ============================================================
-- Non-Repeatable Read -- DEMO (PostgreSQL)  |  Session A = OBSERVER
-- ============================================================
-- Under READ COMMITTED, each statement sees a fresh snapshot, so a
-- value read twice can change between the reads.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT price FROM products WHERE name = 'Laptop Pro';
-- -> 1299.99   (first read)
SELECT pg_sleep(5);
SELECT price FROM products WHERE name = 'Laptop Pro';
-- -> 899.99    <-- changed: non-repeatable read.
COMMIT;
