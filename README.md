# Oracle Database 26ai Free - Docker Compose

![Oracle Database](https://img.shields.io/badge/Oracle-26ai%20Free-F80000?style=for-the-badge&logo=oracle&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![License](https://img.shields.io/badge/License-Oracle%20Free-green?style=for-the-badge)

This project contains the Docker Compose configuration to run Oracle Database 26ai Free.

## Project Structure

> **For a detailed view of the full project structure and navigation guide, see [PROJECT_STRUCTURE.md](docs/PROJECT_STRUCTURE.md)**

```
oracle-26ai-free-docker-compose/
├── docker-compose.yml              # Docker Compose configuration (single file)
├── .env.example                    # Environment variables template
├── manage.ps1                      # PowerShell management script
├── CHANGELOG.md                    # Change history
├── CONTRIBUTING.adoc               # Contribution guide (AsciiDoc)
├── CODE_OF_CONDUCT.md              # Code of conduct
├── LICENSE.md                      # License information
├── scripts/
│   ├── README.md                   # Scripts guide
│   ├── setup/                      # SQL/SH scripts run on database creation
│   └── startup/                    # SQL/SH scripts run on every start
└── docs/
    ├── README.md                   # Documentation index
    ├── CONNECTION_EXAMPLES.md      # Connection examples (Java, Python, Node.js, etc.)
    ├── DOCKER_VOLUMES.md           # Docker volumes management guide
    └── PROJECT_STRUCTURE.md        # Project navigation map
```

## Index

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Access Credentials](#access-credentials)
- [Connect to the Database](#connect-to-the-database)
- [Change the Password](#change-the-password)
- [Data Persistence](#data-persistence)
- [Custom Scripts](#custom-scripts)
- [Useful Commands](#useful-commands)
- [PowerShell Management Script](#powershell-management-script)
- [Advanced Configuration](#advanced-configuration)
- [Troubleshooting](#troubleshooting)
- [Additional Documentation](#additional-documentation)
- [Notes](#notes)
- [License](#license)

---

---

## Features

- **Easy to use** - Start with a single command
- **Data persistence** - Docker-managed volumes
- **Custom scripts** - Support for setup and startup scripts
- **Flexible configuration** - Configurable environment variables
- **Health checks** - Automatic database health monitoring
- **Complete documentation** - Examples for multiple languages
- **Management script** - Included PowerShell utility
- **Resource limits** - Oracle Free caps at 2 CPUs, 2 GB RAM, and 12 GB of user data

## Prerequisites

- Docker or Podman installed
- At least 2GB of available RAM
- Disk space: ~10GB for the image and data

## Quick Start

### 1. Start the container

```powershell
docker-compose up -d
```

### 2. View the logs

```powershell
docker-compose logs -f oracle-db
```

### 3. Wait for the database to be ready

The database is ready when you see `STATUS: healthy` from:

```powershell
docker ps
```

This can take between 1-2 minutes if data already exists, or ~10 minutes the first time.

## Access Credentials

### System Users (Default)

- **SYS user**: `sys` / `OraclePassword123` (SYSDBA)
- **SYSTEM user**: `system` / `OraclePassword123` (Administrator)
- **PDBADMIN user**: `pdbadmin` / `OraclePassword123` (PDB admin)

### Development User (Recommended for testing)

- **User**: `devuser`
- **Password**: `DevPassword123`
- **Database**: `FREEPDB1`
- **Permissions**: Full access (CREATE, SELECT, INSERT, UPDATE, DELETE, EXECUTE)
- **Test schema**: Includes tables, views, procedures, and sample data

**Advantages of using DEVUSER:**
- Avoid using administrator credentials for development
- Pre-configured test schema with sample data
- Full permissions for development and testing
- Unlimited tablespaces

> **Full guide:** [DEVUSER_GUIDE.md](docs/DEVUSER_GUIDE.md) - How to connect, example queries, and more

**IMPORTANT:** Change all passwords in production by editing `ORACLE_PWD` in `.env`

## Connect to the Database

> **For connection examples with Java, Python, Node.js, .NET, PHP, Go, and other tools, see [Connection Examples](docs/CONNECTION_EXAMPLES.md)**

> **Remote Connections Enabled:** The `00_configure_listener.sh` script runs automatically on every start to configure the listener and allow connections from outside the container.

> **Connections from other machines:** If you need to connect from another machine on the network, run `configure-firewall.ps1` as Administrator to configure the Windows Firewall. See [LISTENER_TROUBLESHOOTING.md](docs/LISTENER_TROUBLESHOOTING.md#problema-ora-12541-cannot-connect-desde-otro-equipo-en-la-red)

### From inside the container

```powershell
# As SYSDBA
docker exec -it oracle-26ai-free sqlplus sys/OraclePassword123@FREE as sysdba

# As SYSTEM
docker exec -it oracle-26ai-free sqlplus system/OraclePassword123@FREE

# As Development User (RECOMMENDED)
docker exec -it oracle-26ai-free sqlplus devuser/DevPassword123@FREEPDB1

# Connect to the PDB as PDBADMIN
docker exec -it oracle-26ai-free sqlplus pdbadmin/OraclePassword123@FREEPDB1
```

### From outside the container (SQL*Plus, SQL Developer, etc.)

- **Host**: `localhost`
- **Port**: `1521`
- **SID/Service Name**:
  - For CDB: `FREE`
  - For PDB: `FREEPDB1`

**Connection strings:**

```bash
# CDB as SYSDBA
sqlplus sys/OraclePassword123@//localhost:1521/FREE as sysdba

# CDB as SYSTEM
sqlplus system/OraclePassword123@//localhost:1521/FREE

# PDB as Development User (RECOMMENDED)
sqlplus devuser/DevPassword123@//localhost:1521/FREEPDB1

# PDB as PDBADMIN
sqlplus pdbadmin/OraclePassword123@//localhost:1521/FREEPDB1
```

## Change the Password

To change the password for SYS, SYSTEM, and PDBADMIN users:

```powershell
docker exec oracle-26ai-free ./setPassword.sh <new_password>
```

## Data Persistence

Database data is stored in a **Docker-managed volume** named `oracle-data`. This volume is created automatically when the container starts.

> **For detailed information about backups, restoration, and advanced volume management, see the [Docker Volumes Management Guide](docs/DOCKER_VOLUMES.md)**

### View Docker volumes

```powershell
# List all volumes
docker volume ls

# Inspect the Oracle volume
docker volume inspect oracle-26ai-free_oracle-data
```

### Back up the volume

```powershell
# Create a volume backup
docker run --rm -v oracle-26ai-free_oracle-data:/data -v ${PWD}:/backup ubuntu tar czf /backup/oracle-backup.tar.gz /data
```

### Restore from backup

```powershell
# Restore the volume from backup
docker run --rm -v oracle-26ai-free_oracle-data:/data -v ${PWD}:/backup ubuntu tar xzf /backup/oracle-backup.tar.gz -C /
```

### Delete all data

**CAUTION! This permanently deletes the entire database**

```powershell
# Stop and remove the container
docker-compose down

# Remove the data volume
docker volume rm oracle-26ai-free_oracle-data
```

## Custom Scripts

The project includes scripts that run automatically:

### Startup Scripts (ENABLED)

**Included by default:**
- `00_configure_listener.sh` - Configures the listener for remote connections
- `01_startup_checks.sql` - Database health checks

### Setup Scripts (run once after creating the DB)

**Included by default:**
- `01_create_tablespaces.sql` - Creates custom tablespaces (APP_DATA, APP_INDEXES)
- `02_create_dev_user.sql` - **Creates the development user (DEVUSER) with a complete test schema**
  - User with full permissions
  - Sample tables: DEPARTMENTS, EMPLOYEES, PROJECTS
  - Views, procedures, triggers
  - Pre-loaded sample data

### Add your own scripts

1. Place `.sql` or `.sh` files in:
   - `scripts/setup/` - For one-time execution
   - `scripts/startup/` - For execution on every start

2. Scripts run in alphabetical order

3. For more information, see the [Scripts Guide](scripts/README.md)

## Useful Commands

### Using Docker Compose directly

```powershell
# Start
docker-compose up -d

# Stop
docker-compose stop

# Stop and remove container (data persists)
docker-compose down

# View logs
docker-compose logs -f

# Restart
docker-compose restart

# View status
docker-compose ps
```

## PowerShell Management Script

The project includes a management script [`manage.ps1`](manage.ps1) that simplifies common operations:

### Script Usage

```powershell
# Show help
.\manage.ps1 help

# Start the database
.\manage.ps1 start

# Stop the database
.\manage.ps1 stop

# Restart the database
.\manage.ps1 restart

# View status and container health
.\manage.ps1 status

# View real-time logs
.\manage.ps1 logs

# Connect with SQL*Plus (as SYSTEM)
.\manage.ps1 connect

# Change the password securely
.\manage.ps1 password

# Clean all data (DESTRUCTIVE)
.\manage.ps1 clean
```

## Advanced Configuration

All configuration is centralized in the `.env` file (a copy of `.env.example`):

```bash
cp .env.example .env
```

### Available Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `ORACLE_IMAGE` | `.../free:latest` | Image and tag. Pin a version for reproducibility |
| `ORACLE_PWD` | `OraclePassword123` | Password for SYS/SYSTEM/PDBADMIN |
| `ORACLE_CHARACTERSET` | `AL32UTF8` | Database character set |
| `ENABLE_ARCHIVELOG` | `false` | Archive log (consumes from the 12 GB) |
| `ENABLE_FORCE_LOGGING` | `true` | Force logging |
| `ORACLE_PORT` | `1521` | Host port |
| `ORACLE_SHM_SIZE` | `1gb` | Shared memory |

### Change the Character Set

Edit your `.env`:

```env
ORACLE_CHARACTERSET=UTF8  # or whichever you need
```

> Requires recreating the DB: `docker-compose down -v && docker-compose up -d`

## Troubleshooting

### The container does not start

1. Check the logs: `docker-compose logs`
2. Make sure you have enough disk space
3. Verify that port 1521 is not in use

### The database takes a long time to start

- First time: ~10 minutes (database creation)
- Subsequent starts: 1-2 minutes

### I cannot connect from outside the container

1. Verify that port 1521 is mapped: `docker ps`
2. Verify that the firewall allows connections to port 1521
3. Wait until the status is `healthy`
4. Verify that the listener is running:
   ```powershell
   docker exec oracle-26ai-free lsnrctl status
   ```
5. Check the configuration script logs:
   ```powershell
   docker logs oracle-26ai-free | Select-String "Listener"
   ```
6. If the listener does not respond, restart the container:
   ```powershell
   docker-compose restart
   ```

## Additional Documentation

### Detailed Guides

- **[Initialization Scripts](scripts/README.md)** - Complete guide to setup and startup scripts
- **[Docker Volumes Management](docs/DOCKER_VOLUMES.md)** - Volume backup, restoration, and administration
- **[Connection Examples](docs/CONNECTION_EXAMPLES.md)** - Connections from Java, Python, Node.js, .NET, PHP, Go
- **[Documentation Index](docs/README.md)** - Complete index of all documentation

### Project Information

| File | Description |
|---------|-------------|
| [PROJECT_STRUCTURE.md](docs/PROJECT_STRUCTURE.md) | Complete project navigation map |
| [CHANGELOG.md](CHANGELOG.md) | Change and version log |
| [CONTRIBUTING.adoc](CONTRIBUTING.adoc) | Guide to contributing to the project |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | Community code of conduct |
| [LICENSE.md](LICENSE.md) | License information and terms of use |

### Official Resources

- [Official Oracle Database Free Documentation](https://oracle.com/database/free)
- [Oracle Container Registry](https://container-registry.oracle.com)
- [Docker Documentation](https://docs.docker.com/)
- [Oracle SQL Developer](https://www.oracle.com/database/sqldeveloper/)

## Notes

- This image uses **Oracle Linux 8** as the base
- The Unix user inside the container is `oracle` (uid: 54321)
- Oracle Enterprise Manager (OEM) DB Express is no longer supported in 26ai Free
- Use SQL Developer for graphical administration

---

## License and Code of Conduct

This project contains configurations for Oracle Database 26ai Free, which is subject to the [Oracle Free Use Terms](https://www.oracle.com/downloads/licenses/oracle-free-license.html).

The configurations and documentation are available for free use. See [LICENSE.md](LICENSE.md) for more details.

This project adopts the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code. To contribute, see our [Contribution Guide](CONTRIBUTING.adoc).

---

**Built for the Oracle developer community**
