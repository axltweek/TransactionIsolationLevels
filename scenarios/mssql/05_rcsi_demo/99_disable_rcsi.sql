-- ============================================================
-- RCSI -- DISABLE (run this ALONE when you are done)
-- ============================================================
-- Turn RCSI back OFF so the other scenarios (which rely on default
-- lock-based READ COMMITTED, e.g. the dirty-read FIX) behave correctly.
-- ============================================================

USE master;
GO
ALTER DATABASE isolation_demo SET READ_COMMITTED_SNAPSHOT OFF WITH ROLLBACK IMMEDIATE;
GO
SELECT name, is_read_committed_snapshot_on
FROM sys.databases WHERE name = 'isolation_demo';
-- is_read_committed_snapshot_on = 0  (back to default lock-based READ COMMITTED)
