-- ============================================================
-- Dirty Read Demo (PostgreSQL)
-- NOTE: PostgreSQL does NOT support dirty reads — even at
-- READ UNCOMMITTED it behaves like READ COMMITTED.
-- This scenario demonstrates what *would* happen in a DB that
-- supports dirty reads, and confirms PG's protection.
-- ============================================================

-- === SESSION A: Run first ===
BEGIN;
UPDATE accounts SET balance = balance - 8000 WHERE owner = 'Alice';
-- Do NOT commit yet. Alice's balance is now 2000 in the uncommitted txn.
-- Switch to Session B.

-- === SESSION B: Run while Session A is open ===
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN;
SELECT owner, balance FROM accounts WHERE owner = 'Alice';
-- PostgreSQL: returns 10000.00 (original committed value — no dirty read)
-- A DB that supports dirty reads would return 2000.00 here.
COMMIT;

-- === SESSION A: Continue ===
ROLLBACK;
-- Alice is safely back at 10000.00. The "transfer" never happened.

-- Reset check
SELECT owner, balance FROM accounts;
