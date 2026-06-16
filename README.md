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

The scenario SQL files live in `scenarios/` on your local machine. Open them directly in CloudBeaver:

1. In the SQL editor toolbar, click **Open SQL Script** (folder icon)
2. Navigate to your local `scenarios/postgres/` or `scenarios/mssql/` folder
3. Open the file — it loads into the editor ready to run

Each script is annotated with `=== SESSION A ===` / `=== SESSION B ===` blocks. Paste each block into a separate CloudBeaver query tab and follow the numbered steps to observe the anomaly live.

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

### PostgreSQL

| File | Anomaly demonstrated |
|---|---|
| `scenarios/postgres/01_dirty_read.sql` | Dirty read — PG prevents it even at READ UNCOMMITTED |
| `scenarios/postgres/02_nonrepeatable_read.sql` | Non-repeatable read at READ COMMITTED vs REPEATABLE READ |
| `scenarios/postgres/03_phantom_read.sql` | Phantom read — PG REPEATABLE READ prevents it (exceeds SQL standard) |
| `scenarios/postgres/04_lost_update.sql` | Lost update + fix with `FOR UPDATE` |
| `scenarios/postgres/05_write_skew.sql` | Write skew at REPEATABLE READ + fix with SERIALIZABLE (SSI) |

### MS SQL Server

| File | Anomaly demonstrated |
|---|---|
| `scenarios/mssql/01_dirty_read.sql` | Dirty read with READ UNCOMMITTED and `WITH (NOLOCK)` |
| `scenarios/mssql/02_nonrepeatable_read.sql` | Non-repeatable read at READ COMMITTED vs REPEATABLE READ |
| `scenarios/mssql/03_phantom_read.sql` | Phantom read — allowed at REPEATABLE READ, blocked at SERIALIZABLE |
| `scenarios/mssql/04_snapshot_isolation.sql` | SNAPSHOT isolation + update conflict detection |
| `scenarios/mssql/05_rcsi_demo.sql` | Read Committed Snapshot Isolation (RCSI) — readers never block writers |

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
- RCSI and Snapshot Isolation require one-time `ALTER DATABASE` commands included in the respective scenario scripts.
- Tested on Docker Desktop for Windows and macOS. On Apple Silicon add `platform: linux/amd64` to the `mssql` and `mssql-init` services if the image fails to pull.
