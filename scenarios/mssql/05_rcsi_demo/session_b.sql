-- ============================================================
-- RCSI -- DEMO (SQL Server)   |   Session B = READER (observes no blocking)
-- ============================================================
-- PREREQUISITE: run 00_enable_rcsi.sql once first.
-- With RCSI on, this reader is served the last COMMITTED row version from the
-- version store and never waits for Session A's uncommitted write.
-- ============================================================

USE isolation_demo;
GO

SELECT owner, balance FROM accounts WHERE owner = 'Carol';
-- -> 7500.00 returned IMMEDIATELY (last committed version).
--   With RCSI OFF this SELECT would BLOCK until Session A commits.
