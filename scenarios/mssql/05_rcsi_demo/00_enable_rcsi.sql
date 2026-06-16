-- ============================================================
-- RCSI -- one-time ENABLE (run this ALONE, first)
-- ============================================================
-- READ_COMMITTED_SNAPSHOT changes how the default READ COMMITTED level
-- behaves: reads use row versions (tempdb) instead of shared locks.
-- WITH ROLLBACK IMMEDIATE drops other open connections, so run this in
-- a tab by itself BEFORE opening the session_a / session_b tabs.
-- ============================================================

USE master;
GO
ALTER DATABASE isolation_demo SET READ_COMMITTED_SNAPSHOT ON WITH ROLLBACK IMMEDIATE;
GO
SELECT name, is_read_committed_snapshot_on
FROM sys.databases WHERE name = 'isolation_demo';
-- is_read_committed_snapshot_on = 1  (RCSI is now ON)
