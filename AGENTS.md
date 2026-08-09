# AGENTS.md

Guide for agents (opencode, Claude Code, Codex, Gemini) working on this repo.
**What it is:** a Docker Compose setup to run **Oracle Database 26ai Free** (official image `container-registry.oracle.com/database/free:latest`) with initialization scripts and persistence ready. Documentation in English.

## Stack at a glance

- **Image:** `container-registry.oracle.com/database/free:latest` (service `oracle-db`, container `oracle-26ai-free`).
- **Port:** `1521` (Oracle Listener).
- **Logical containers:** CDB `FREE` . PDB `FREEPDB1`.
- **Persistence:** Docker volume `oracle-data` -> `/opt/oracle/oradata`.
- **Healthcheck:** `SELECT 1 FROM DUAL` as `system@FREEPDB1`; `start_period: 120s` (the DB takes time to start).

## Architecture - key files

| File | Role |
|---|---|
| `docker-compose.yml` | **Single** Compose file: uses `${VAR:-default}` from `.env`, mounts scripts `:ro`, `init: true`, healthcheck to `FREEPDB1`, limits and `ulimits`. |
| `.env.example` | Variable template (copy to `.env`). |
| `manage.ps1` | PowerShell wrapper (Windows): `start\|stop\|restart\|status\|logs\|connect\|password\|clean`. |
| `scripts/setup/` | SQL/SH that run **once** after the DB is created. |
| `scripts/startup/` | SQL/SH that run **on every start** of the container. |
| `docs/` | Guides: connections, volumes, structure, devuser, listener, remote connection. |

## Conventions (what the environment does not tell you)

These are the unwritten rules - they do not appear in a `--help` or in a single file:

- **Two script phases, separate folders:**
  - `setup/` = **idempotency expected, but only runs after creating the DB** (emptying the volume is what retriggers it). Create permanent objects (tablespaces, users, schemas).
  - `startup/` = runs on **every start**. Use for healthchecks, listener config, verifications.
- **Alphanumeric order.** Name with a numeric prefix: `00_`, `01_`, `02_`... They run in that order within each folder.
- **Supported types:** `.sql` and `.sh`. Can be mixed in the same folder.
- **SQL touching the PDB must open an explicit session:** every `.sql` script that creates/modifies app objects starts with `ALTER SESSION SET CONTAINER = FREEPDB1;`. Without this, it falls to the CDB and objects do not end up where expected.
- **`.sh` scripts** run in the container with `bash`; useful for listener and diagnostics (see `startup/00_configure_listener.sh`).
- **Basic vs advanced:** no longer applies. There is a single `docker-compose.yml` with everything configurable via `.env` (`${VAR:-default}`).
- **Credentials:** the users (`SYS`/`SYSTEM`/`PDBADMIN` via `ORACLE_PWD`; `devuser` created by `setup/02_create_dev_user.sql`) and their default passwords are in `README.md` -> "Access Credentials" and in `.env.example`. **Do not repeat values here**; consult those sources. In production, rotate via `ORACLE_PWD` or `manage.ps1 password`. Do not commit a real `.env`.

## Common tasks

### Start the DB
```bash
docker-compose up -d
docker-compose logs -f oracle-db
```
**Done when:** `docker-compose ps` shows `(healthy)`. Budget ~2 min for the `start_period`. If it does not become healthy, see "Diagnostics" below.

### Add a setup script (object creation)
1. Create `scripts/setup/NN_name.sql` with a prefix that respects the desired order.
2. Start the SQL with `ALTER SESSION SET CONTAINER = FREEPDB1;` if it touches the PDB.
3. Retrigger: setup scripts only run after creating the DB -> `docker-compose down -v` removes the volume and forces recreation.
   ```bash
   docker-compose down -v && docker-compose up -d
   ```
**Done when:** the container log shows the script execution **and** the object exists (`SELECT ... FROM dba_objects WHERE owner='DEVUSER'` connected to `FREEPDB1`).

### Add a startup script (every start)
1. Create `scripts/startup/NN_name.{sql,sh}`.
2. No `down -v` required: a `docker-compose restart oracle-db` is enough.
**Done when:** the log shows execution on the current start.

### Change the password
```powershell
.\manage.ps1 password     # Windows
```
Or edit `ORACLE_PWD` and recreate (note: changing `ORACLE_PWD` after the first creation does not rehash existing passwords - use `ALTER USER` or the wrapper).

### Reset everything (destructive)
```bash
docker-compose down -v   # -v removes oracle-data
```
**Done when:** `docker volume ls | grep oracle-data` returns nothing. The next `up -d` recreates the DB from scratch and retriggers `setup/`.

## Diagnostics (when it does not start or connect)

- **Does not become healthy:** `docker-compose logs --tail=200 oracle-db`. Look for `DATABASE IS READY TO USE`. If it does not appear, the DB is still starting - wait (shm 1gb, first starts are slow).
- **Listener / remote connection:** see `docs/LISTENER_TROUBLESHOOTING.md` and `docs/REMOTE_CONNECTION_GUIDE.md`. The script `startup/00_configure_listener.sh` already configures the listener.
- **Script did not run:** confirm the phase (`setup` only runs on recreation; `startup` on every restart) and that the numeric prefix sorts before the existing ones.
- **Object created in the wrong container:** the SQL did not do `ALTER SESSION SET CONTAINER = FREEPDB1;` and fell to the CDB `FREE`.

## Contribution rules

- Keep the single `docker-compose.yml` as the source of truth for service logic.
- Every new SQL on the PDB carries the `ALTER SESSION SET CONTAINER`.
- Documentation and comments **in English**, consistent with the rest of the repo.
- Do not commit `.env`, backups or volume data.
- See `CONTRIBUTING.adoc` and `CHANGELOG.md` for the change flow.

## Doc pointers

Point here depending on the task; do not load everything at once:

- **Connect (Java/Python/Node/...):** `docs/CONNECTION_EXAMPLES.md`
- **Volume management / backups:** `docs/DOCKER_VOLUMES.md`
- **Project map:** `docs/PROJECT_STRUCTURE.md`
- **devuser (test schema):** `docs/DEVUSER_GUIDE.md`
- **Listener troubleshooting:** `docs/LISTENER_TROUBLESHOOTING.md`
- **Remote connection:** `docs/REMOTE_CONNECTION_GUIDE.md`
- **Change history:** `CHANGELOG.md`
