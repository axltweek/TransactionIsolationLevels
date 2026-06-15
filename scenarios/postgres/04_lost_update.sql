-- ============================================================
-- Lost Update (PostgreSQL)
-- The classic read-modify-write race condition.
-- Two sessions read the same value, compute independently,
-- and write back — the first write is silently overwritten.
-- ============================================================

-- Reset state
UPDATE accounts SET balance = 10000.00 WHERE owner = 'Alice';

-- === SESSION A: Run first ===
BEGIN;
SELECT balance FROM accounts WHERE owner = 'Alice'; -- 10000.00
-- Decide to add a 500 bonus (computed in application code)
-- (Switch to Session B and let it complete, then come back)
UPDATE accounts SET balance = 10000 + 500 WHERE owner = 'Alice'; -- writes 10500
COMMIT;

-- === SESSION B: Run while Session A is between SELECT and UPDATE ===
BEGIN;
SELECT balance FROM accounts WHERE owner = 'Alice'; -- also 10000.00
-- Decide to add 200 interest (also computed in application)
UPDATE accounts SET balance = 10000 + 200 WHERE owner = 'Alice'; -- writes 10200
COMMIT;

-- Result: depends on timing. One write wins, the other is lost.
-- Expected: 10700 (500 + 200). Actual: 10500 or 10200.
SELECT owner, balance FROM accounts WHERE owner = 'Alice';

-- ----
-- Fix: use FOR UPDATE to serialize the reads.
-- Session B will BLOCK until Session A commits, then reads
-- the post-commit value — no lost update possible.
BEGIN;
SELECT balance FROM accounts WHERE owner = 'Alice' FOR UPDATE;
UPDATE accounts SET balance = balance + 500 WHERE owner = 'Alice';
COMMIT;
