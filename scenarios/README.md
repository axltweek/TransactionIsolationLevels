# Scenarios

Each subfolder is **one demonstration**. It contains two scripts that run as
two genuinely concurrent database sessions:

- `session_a.sql` -- the **observer** ("master"): where you watch the
  anomaly's effect (or its absence, in a `_fix`).
- `session_b.sql` -- the **creator**: the concurrent transaction that causes
  the interference, and which restores the original data at the end
  (scenarios are self-resetting).

Folders ending in `_demo` show the anomaly occurring; the matching `_fix`
folder shows a higher isolation level (or locking clause) preventing it.

## How to run a scenario

1. Open `session_a.sql` in one CloudBeaver SQL tab (connection: the matching
   PostgreSQL or `isolation_demo` SQL Server connection).
2. Open `session_b.sql` from the same folder in a **second** tab.
3. Run **all** of `session_a.sql` first (Execute Script), then immediately run
   all of `session_b.sql` in the other tab.

The `WAITFOR DELAY` (SQL Server) / `pg_sleep()` (PostgreSQL) calls interleave
the two sessions on a timer, so you don't have to click with precise timing.
A run takes about 5-8 seconds.

> Two separate files = two separate connections = real concurrency. Running
> both blocks in a single tab would nest them into one transaction, which is
> why each session is its own file.

## Note on the SQL Server RCSI demo

`mssql/05_rcsi_demo` toggles a database-level setting that drops other
connections, so it has its own steps:

1. Run `00_enable_rcsi.sql` alone first.
2. Run `session_a.sql` then `session_b.sql` as usual.
3. Run `99_disable_rcsi.sql` when finished, so the other scenarios (which rely
   on default lock-based READ COMMITTED) behave correctly.
