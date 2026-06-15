-- ============================================================
-- Write Skew (PostgreSQL)
-- Two transactions each check a condition, then both update
-- based on it — violating an invariant that neither transaction
-- alone would violate. Requires SERIALIZABLE to prevent.
-- ============================================================

-- Invariant: at least one doctor must be on call at all times.

-- Reset
UPDATE on_call SET is_active = TRUE WHERE shift_date = CURRENT_DATE;
SELECT doctor_name, is_active FROM on_call WHERE shift_date = CURRENT_DATE;
-- Dr. Smith: TRUE, Dr. Jones: TRUE

-- === SESSION A: Run first ===
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ; -- NOT SERIALIZABLE
BEGIN;
SELECT COUNT(*) FROM on_call WHERE shift_date = CURRENT_DATE AND is_active = TRUE;
-- Returns 2. Invariant holds. Safe to go off-call.
-- (Switch to Session B and let it run, then come back)
UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Smith' AND shift_date = CURRENT_DATE;
COMMIT;

-- === SESSION B: Run while Session A is between SELECT and UPDATE ===
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
BEGIN;
SELECT COUNT(*) FROM on_call WHERE shift_date = CURRENT_DATE AND is_active = TRUE;
-- Also returns 2. Invariant holds. Safe to go off-call.
UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Jones' AND shift_date = CURRENT_DATE;
COMMIT;

-- Result: BOTH doctors are off-call. Invariant violated!
SELECT doctor_name, is_active FROM on_call WHERE shift_date = CURRENT_DATE;

-- ----
-- Fix: use SERIALIZABLE.
-- PostgreSQL's SSI detects the read-write dependency cycle
-- and aborts one of the two transactions.
UPDATE on_call SET is_active = TRUE WHERE shift_date = CURRENT_DATE;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN;
SELECT COUNT(*) FROM on_call WHERE shift_date = CURRENT_DATE AND is_active = TRUE;
UPDATE on_call SET is_active = FALSE WHERE doctor_name = 'Dr. Smith' AND shift_date = CURRENT_DATE;
COMMIT;
-- One of the two concurrent SERIALIZABLE transactions will get:
-- ERROR: could not serialize access due to read/write dependencies among transactions
