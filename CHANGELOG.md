# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

### Changed

#### Consolidation
- Merged `docker-compose.yml` and `docker-compose.advanced.yml` into a single `docker-compose.yml` configured via `.env`
- All configuration now driven by `${VAR:-default}` environment variable interpolation
- Healthcheck now targets FREEPDB1 (PDB) instead of FREE (CDB)
- Added resource limits (2 CPU / 2GB), `init: true`, `ulimits`, and an explicit network name
- `ENABLE_ARCHIVELOG` default changed from `true` to `false`
- Volume renamed to `oracle-26ai-free_oracle-data`
- All documentation translated to English and emojis removed
- Deleted obsolete `docs/RESUMEN_ACTUALIZACION.md`

---

## [1.0.0] - 2025-10-19

### Added

#### Docker Configuration
- `docker-compose.yml` - Basic Docker Compose configuration
- `docker-compose.advanced.yml` - Advanced configuration with environment variables
- `.env.example` - Environment variable template
- `.gitignore` - Exclusion of sensitive files

#### Management Scripts
- `manage.ps1` - PowerShell script for container management
  - Commands: start, stop, restart, status, logs, connect, password, clean

#### Initialization Scripts
- `scripts/setup/01_create_tablespaces.sql` - Creation of custom tablespaces
- `scripts/setup/02_create_dev_user.sql` - Creation of a development user with a full schema
- `scripts/startup/00_configure_listener.sh` - Listener configuration for remote connections
- `scripts/startup/01_startup_checks.sql` - Health checks at startup

#### Documentation
- `README.md` - Main documentation with quick start
- `docs/CONNECTION_EXAMPLES.md` - Connection examples for multiple languages
  - Java, Python, Node.js, .NET, PHP, Go, Spring Boot
- `docs/DOCKER_VOLUMES.md` - Complete volume management guide
- `docs/README.md` - Documentation index
- `scripts/README.md` - Initialization scripts guide
- `CHANGELOG.md` - Change log

### Configuration

#### Database
- Exposed port: 1521
- Services: FREE (CDB), FREEPDB1 (PDB)
- Users: SYS, SYSTEM, PDBADMIN
- Character set: AL32UTF8
- Archive log: Enabled
- Force logging: Enabled

#### Docker
- Image: `container-registry.oracle.com/database/free:latest`
- Docker-managed volume: `oracle-data`
- Health checks configured
- Bridge network
- No resource limits (CPU/RAM)
- Shared memory: 1GB

### Key Features

- Data persistence with Docker volumes
- Custom setup and startup scripts
- Configuration via environment variables
- Automatic health checks
- Documented backup and restore
- Connection examples for 7+ languages
- PowerShell management script
- Complete documentation

---

## Change Types

- `Added` - For new features
- `Changed` - For changes in existing functionality
- `Deprecated` - For features that will be removed soon
- `Removed` - For features removed
- `Fixed` - For bug fixes
- `Security` - For security vulnerabilities
