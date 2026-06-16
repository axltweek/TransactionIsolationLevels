# Transaction Isolation Levels — Sandbox

A Docker-based playground for exploring transaction isolation levels in **PostgreSQL 16** and **MS SQL Server 2022** — side by side, with runnable scenarios for every classic concurrency anomaly.

Companion to the [Transaction Isolation Levels](https://axltweek.netlify.app/blog/transaction-isolation-levels) blog post.

---

## What's Inside

| Service | Image | Port |
|---|---|---|
| PostgreSQL 16 | `postgres:16` | `5432` |
| MS SQL Server 2022 Express | `mcr.microsoft.com/mssql/server:2022-latest` | `1433` |
| CloudBeaver (web SQL IDE) | `dbeaver/cloudbeaver:latest` | `8978` |

Both databases are pre-initialized with the same sample schema and seed data. CloudBeaver connects to both from a single browser UI — open two query tabs side by side to simulate concurrent sessions.

---

## Getting Started

**Prerequisites:** [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or Docker Engine + Compose plugin).

```bash
git clone https://github.com/axltweek/TransactionIsolationLevels.git
cd TransactionIsolationLevels

# Copy the example env file — defaults work out of the box
cp .env.example .env

docker compose up -d
```

Wait about 45 seconds for SQL Server to initialize, then verify:

```bash
docker compose logs mssql-init
# Should end with: "MSSQL initialized successfully."
```

---

## Configuration

All credentials and ports live in `.env` (copied from `.env.example`). The defaults are fine for local use:

| Variable | Default | Purpose |
|---|---|---|
| `POSTGRES_PASSWORD` | `demo123` | PostgreSQL demo user password |
| `MSSQL_SA_PASSWORD` | `Demo@123456` | SQL Server SA password |
| `POSTGRES_PORT` | `5432` | Host port for PostgreSQL |
| `MSSQL_PORT` | `1433` | Host port for SQL Server |
| `CB_PORT` | `8978` | Host port for CloudBeaver |

Change ports in `.env` if they conflict with something already running on your machine — no other files need updating.

---

## Connecting via CloudBeaver

Open **http://localhost:8978** in your browser. On first launch CloudBeaver shows a one-time setup wizard — create any admin account you like. Once done, use `docker compose stop` / `start` to pause and resume; the workspace volume persists your connections. Only `docker compose down -v` wipes it.

**Add PostgreSQL connection:**
- Driver: PostgreSQL
- Host: `postgres`, Port: `5432` — use the service name, not `localhost`
- Database: `isolation_demo`
- User: `demo`, Password: `demo123`

**Add SQL Server connection:**
- Driver: SQL Server
- Host: `mssql`, Port: `1433` — use the service name, not `localhost`
- User: `sa`, Password: `Demo@123456`
- Database: `isolation_demo`
- ☑ Trust server certificate

> **Tip — persist connections across restarts:** once you've added both connections, run `docker compose stop` instead of `docker compose down`. The `cb_workspace` volume is preserved, so your connections survive restarts. Only use `down -v` when you want a completely clean slate.

---

## Running Scenario Scripts

Each scenario is a **folder** containing two scripts that run as two genuinely concurrent sessions:

- `session_a.sql` — the **observer** (the "master" session, where you watch the anomaly's effect or its absence)
- `session_b.sql` — the **creator** (the concurrent transaction that interferes, and which restores the original data at the end — scenarios are self-resetting)

Folders ending in `_demo` show the anomaly happening; the matching `_fix` folder shows a higher isolation level (or locking clause) preventing it.

**To run a scenario:**

1. Open `session_a.sql` in one CloudBeaver SQL tab (it loads from `scenarios/postgres/<folder>/` or `scenarios/mssql/<folder>/`).
2. Open `session_b.sql` from the same folder in a **second** tab.
3. Run **all** of `session_a.sql` first (Execute Script), then immediately run all of `session_b.sql` in the other tab.

The `WAITFOR DELAY` (SQL Server) / `pg_sleep()` (PostgreSQL) calls interleave the two sessions on a timer, so you don't have to click with split-second precision — you have a few seconds to switch tabs. A run takes about 5–8 seconds.

> **Why two files?** Two separate files mean two separate connections, which is the only way to get real concurrency. Running both blocks in a single tab would nest them into one transaction — which silently breaks every demo.

> **SQL Server RCSI demo** (`mssql/05_rcsi_demo`) toggles a database-level setting that drops other connections, so it has extra steps: run `00_enable_rcsi.sql` alone first, then `session_a.sql` / `session_b.sql`, then `99_disable_rcsi.sql` when done (so the other scenarios keep their default lock-based behavior). See `scenarios/README.md`.

---

## Sample Schema

Both databases contain the same four tables:

```
accounts  — owner + balance  (dirty read, non-repeatable read, lost update demos)
products  — name + price     (non-repeatable read demo)
orders    — FK to products   (background data)
on_call   — doctor + shift   (write skew demo)
```

Seed data: Alice (10,000), Bob (5,000), Carol (7,500) in accounts; four products; two doctors on call today.

---

## Scenarios

Each row is a folder holding `session_a.sql` + `session_b.sql`.

### PostgreSQL

| Folder | What it shows |
|---|---|
| `postgres/01_dirty_read_demo/` | PostgreSQL refuses dirty reads even at READ UNCOMMITTED — observer reads only committed data |
| `postgres/02_nonrepeatable_read_demo/` · `_fix/` | A value changes between two reads (READ COMMITTED) → prevented at REPEATABLE READ |
| `postgres/03_phantom_read_demo/` · `_fix/` | A new row appears in a re-run query (READ COMMITTED) → prevented at REPEATABLE READ (PG exceeds the standard) |
| `postgres/04_lost_update_demo/` · `_fix/` | One update silently overwrites another → prevented with `SELECT … FOR UPDATE` |
| `postgres/05_write_skew_demo/` · `_fix/` | Two non-conflicting writes break an invariant (REPEATABLE READ) → SERIALIZABLE/SSI aborts one |

### MS SQL Server

| Folder | What it shows |
|---|---|
| `mssql/01_dirty_read_demo/` · `_fix/` | `WITH (NOLOCK)` reads an uncommitted value → default READ COMMITTED blocks instead |
| `mssql/02_nonrepeatable_read_demo/` · `_fix/` | A value changes between two reads (READ COMMITTED) → prevented at REPEATABLE READ |
| `mssql/03_phantom_read_demo/` · `_fix/` | A new row appears at REPEATABLE READ → blocked by range locks at SERIALIZABLE |
| `mssql/04_snapshot_isolation_demo/` | SNAPSHOT gives a consistent transaction-start view; writers don't block readers |
| `mssql/04_snapshot_update_conflict/` | Two SNAPSHOT writers on one row → the second aborts (Msg 3960) |
| `mssql/05_rcsi_demo/` | RCSI: a reader is served the last committed version and never blocks on a writer |

---

## Tear Down

```bash
# Stop containers, keep all data intact
docker compose stop

# Remove containers (data survives — it's in ./data/)
docker compose down

# Full reset — wipe all data and start fresh
docker compose down && rm -rf data/postgres/* data/mssql/* data/cloudbeaver/*
```

Data is stored in `./data/` as bind mounts, not Docker named volumes, so `docker compose down -v` does nothing special here — `-v` only removes named volumes.

---

## Notes

- SQL Server uses `Demo@123456` as the SA password — meets the complexity requirement for the image.
- The `mssql-init` container runs once and exits (`restart: no`). If it fails, check `docker compose logs mssql-init`. To re-run: `docker compose up mssql-init`.
- Snapshot Isolation's one-time `ALTER DATABASE … ALLOW_SNAPSHOT_ISOLATION ON` is included inline in its scenario (safe to re-run). RCSI's toggle drops connections, so it lives in separate `00_enable_rcsi.sql` / `99_disable_rcsi.sql` files — run them around the demo and turn RCSI back off afterward.
- Tested on Docker Desktop for Windows and macOS. On Apple Silicon add `platform: linux/amd64` to the `mssql` and `mssql-init` services if the image fails to pull.
