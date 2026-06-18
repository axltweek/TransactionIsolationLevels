-- ============================================================
-- Lost Update -- DEMO (PostgreSQL)   |   Session B = CREATOR
-- ============================================================

BEGIN;
SELECT balance FROM accounts WHERE owner = 'Alice';   -- also -> 10000.00 (compute +200)
SELECT pg_sleep(10);
-- 10000 = the value this session read and is holding (a bound parameter in real code).
-- It writes 10000 + 200, never seeing A's committed 10500 -- so A's update is lost.
UPDATE accounts SET balance = 10000 + 200 WHERE owner = 'Alice';   -- writes 10200, overwriting A's 10500
COMMIT;
SELECT owner, balance FROM accounts WHERE owner = 'Alice';   -- -> 10200: A's +500 LOST (expected 10700)
SELECT pg_sleep(1);
UPDATE accounts SET balance = 10000.00 WHERE owner = 'Alice';   -- self-reset
