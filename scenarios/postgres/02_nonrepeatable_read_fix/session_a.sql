-- ============================================================
-- Non-Repeatable Read -- FIX (PostgreSQL)   |  Session A = OBSERVER
-- ============================================================
-- REPEATABLE READ takes one snapshot at transaction start, so every read in
-- the transaction sees the same data.
-- HOW TO RUN
--   1. Open this file on the "PostgreSQL -- Session A" connection.
--   2. Open session_b.sql on the "PostgreSQL -- Session B" connection.
--      IMPORTANT: two SEPARATE connections = two real sessions. Two tabs on
--      the SAME connection share one session and the demo silently fails.
--   3. Run all of Session A first, then run Session B.
-- ============================================================

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT price FROM products WHERE name = 'Laptop Pro';   -- -> 1299.99
SELECT pg_sleep(5);
SELECT price FROM products WHERE name = 'Laptop Pro';   -- -> 1299.99 (unchanged)
COMMIT;
