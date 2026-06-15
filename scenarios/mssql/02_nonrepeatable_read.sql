-- ============================================================
-- Non-Repeatable Read (SQL Server)
-- At READ COMMITTED (lock-based), shared locks are released
-- immediately after each row is read, so a concurrent commit
-- between two reads in the same transaction is visible.
-- REPEATABLE READ holds shared locks until commit, preventing this.
-- ============================================================

USE isolation_demo;

-- === SESSION A: Run first ===
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;

SELECT price FROM products WHERE name = 'Laptop Pro';
-- Returns: 1299.99

-- (Switch to Session B and let it run to completion, then come back)

SELECT price FROM products WHERE name = 'Laptop Pro';
-- At READ COMMITTED:  returns 899.99 (Session B's commit is visible)
-- At REPEATABLE READ: returns 1299.99 (shared lock held — Session B blocked)

COMMIT;

-- === SESSION B: Run while Session A is between its two SELECTs ===
BEGIN TRANSACTION;
UPDATE products SET price = 899.99 WHERE name = 'Laptop Pro';
COMMIT;

-- Reset
UPDATE products SET price = 1299.99 WHERE name = 'Laptop Pro';
