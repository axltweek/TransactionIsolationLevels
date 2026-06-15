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
docker compose up -d
```

Wait about 30 seconds for SQL Server to initialize, then verify:

```bash
docker compose logs mssql-init
# Should end with: "MSSQL initialized successfully."
```

---

## Connecting via CloudBeaver

Open **http://localhost:8978** in your browser.

On first launch, CloudBeaver will prompt you to create an admin account — use any credentials you like.

**Add PostgreSQL connection:**
- Driver: PostgreSQL
- Host: `localhost`, Port: `5432`
- Database: `isolation_demo`
- User: `demo`, Password: `demo123`

**Add SQL Server connection:**
- Driver: SQL Server
- Host: `localhost`, Port: `1433`
- User: `sa`, Password: `Demo@123456`
- Database: `isolation_demo`
- ☑ Trust server certificate

---

## Sample Schema

Both databases contain the same four tables:

```
accounts  — owner + balance  (for dirty read, non-repeatable read, lost update demos)
products  — name + price     (for non-repeatable read demo)
orders    — FK to products   (background data)
on_call   — doctor + shift   (for write skew demo)
```

Seed data: Alice (10,000), Bob (5,000), Carol (7,500) in accounts; four products; two doctors on call today.

---

## Scenarios

Each script is self-contained and annotated with `=== SESSION A ===` / `=== SESSION B ===` blocks. Open the file, paste each session's block into a separate CloudBeaver query tab, and follow the numbered steps.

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
docker compose down -v   # -v removes volumes and wipes all data
```

---

## Notes

- SQL Server uses `Demo@123456` as the SA password — meets the complexity requirement for the image.
- The `mssql-init` container runs once and exits (`restart: no`). If it fails, check `docker compose logs mssql-init`.
- RCSI and Snapshot Isolation require one-time `ALTER DATABASE` commands included in the respective scenario scripts.
- Tested on Docker Desktop for Windows and macOS. On Apple Silicon add `platform: linux/amd64` to the `mssql` and `mssql-init` services if the image fails to pull.
