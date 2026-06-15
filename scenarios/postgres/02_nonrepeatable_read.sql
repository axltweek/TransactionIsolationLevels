-- ============================================================
-- Non-Repeatable Read (PostgreSQL)
-- At READ COMMITTED, a value read twice in the same transaction
-- can change if another transaction commits between the reads.
-- ============================================================

-- === SESSION A: Run first ===
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN;

-- First read
SELECT price FROM products WHERE name = 'Laptop Pro';
-- Returns: 1299.99

-- (Switch to Session B and let it run to completion, then come back)

-- Second read — same query, same transaction
SELECT price FROM products WHERE name = 'Laptop Pro';
-- At READ COMMITTED:  returns 899.99 (flash sale price from Session B)
-- At REPEATABLE READ: returns 1299.99 (your snapshot is locked in)

COMMIT;

-- === SESSION B: Run while Session A is between its two SELECTs ===
BEGIN;
UPDATE products SET price = 899.99 WHERE name = 'Laptop Pro';
COMMIT;

-- Reset
UPDATE products SET price = 1299.99 WHERE name = 'Laptop Pro';
