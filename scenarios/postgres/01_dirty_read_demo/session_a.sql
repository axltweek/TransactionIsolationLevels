-- ============================================================
-- Dirty Read -- DEMO (PostgreSQL)   |   Session A = OBSERVER
-- ============================================================
-- PostgreSQL does NOT support dirty reads. Even READ UNCOMMITTED is
-- treated as READ COMMITTED. This reader never sees Session B's
-- uncommitted value -- it always reads committed data.
-- HOW TO RUN
--   1. Open this file in one CloudBeaver SQL tab.
--   2. Open the other session_*.sql from this folder in a SECOND tab.
--   3. Run Session A's whole script first (Execute Script), then
--      immediately run Session B's. The delays interleave them
--      automatically -- no precise timing needed (~5-8s total).
-- ============================================================

BEGIN;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;   -- PostgreSQL treats this as READ COMMITTED
SELECT pg_sleep(3);   -- let Session B start its uncommitted UPDATE
SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- -> 10000.00  (committed value). A dirty-read-capable DB would show 2000.00.
COMMIT;
