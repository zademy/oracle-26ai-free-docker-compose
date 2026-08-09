# Oracle Database 26ai Free Project Structure

## Overview

```
oracle-26ai-free-docker-compose/
│
├── Docker Files
│   └── docker-compose.yml              # Single Compose file, configured via .env
│
├── Configuration
│   ├── .env.example                    # Environment variable template
│   └── .gitignore                      # Files excluded from Git
│
├── Management Scripts
│   └── manage.ps1                      # PowerShell utility (start, stop, logs, etc.)
│
├── Database Scripts
│   └── scripts/
│       ├── README.md                   # Scripts guide
│       ├── setup/                      # Run once when the DB is created
│       │   ├── 01_create_tablespaces.sql
│       │   └── 02_create_app_user.sql
│       └── startup/                    # Run on every start
│           └── 01_startup_checks.sql
│
├── Documentation
│   ├── README.md                       # Main documentation - START HERE
│   ├── docs/
│   │   ├── README.md                   # Documentation index
│   │   ├── CONNECTION_EXAMPLES.md      # Examples: Java, Python, Node.js, etc.
│   │   └── DOCKER_VOLUMES.md           # Volume management and backups
│   │
│   ├── CHANGELOG.md                    # Change history
│   ├── LICENSE.md                      # License information
│   └── CONTRIBUTING.md                 # Contribution guide
│
└── This File
    └── PROJECT_STRUCTURE.md            # Project navigation
```

---

## Quick Navigation Map

### Getting Started

| Document | Purpose | Audience |
|-----------|-----------|-----------|
| [README.md](README.md) | **START HERE** - Quick start guide | Everyone |
| [docker-compose.yml](docker-compose.yml) | Ready-to-use Docker configuration | Users |

### Detailed Documentation

| Document | Contents | When to Use |
|-----------|-----------|---------------|
| [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md) | Connections from 7+ languages | Connecting your app to Oracle |
| [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md) | Backups, restore, migration | Managing data |
| [scripts/README.md](scripts/README.md) | Custom scripts guide | Automating tasks |

### Development and Contribution

| Document | Contents | When to Use |
|-----------|-----------|---------------|
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to contribute to the project | Before opening a PR |
| [CHANGELOG.md](CHANGELOG.md) | Version history | Reviewing changes |
| [LICENSE.md](LICENSE.md) | Terms of use | Legal matters |

---

## Common Use Cases

### Case 1: "I want to start Oracle Database quickly"

```
1. README.md ("Quick Start" section)
2. docker-compose up -d
3. Done!
```

### Case 2: "I need to connect my Java/Python/Node.js application"

```
1. docs/CONNECTION_EXAMPLES.md
2. Find your language
3. Copy and adapt the example
```

### Case 3: "I want to back up my database"

```
1. docs/DOCKER_VOLUMES.md
2. "Backup and Restore" section
3. Run the commands
```

### Case 4: "I need to run scripts when the DB starts"

```
1. scripts/README.md
2. Create a script in scripts/setup/ or scripts/startup/
3. Mount them in docker-compose.yml
```

### Case 5: "I want to manage the container easily"

```
1. manage.ps1 help
2. Use commands: start, stop, logs, connect, etc.
```

---

## Project Components

### Docker Compose

#### docker-compose.yml
```yaml
Single consolidated Compose file configured via .env
Port 1521 exposed
Docker-managed volume: oracle-26ai-free_oracle-data
Health checks targeting FREEPDB1
Resource limits (CPU/RAM), init: true, ulimits
Setup and startup scripts mounted read-only
```

### Management Script (manage.ps1)

```powershell
Available commands:
├── start       # Start container
├── stop        # Stop container
├── restart     # Restart container
├── status      # View status
├── logs        # View real-time logs
├── connect     # Connect with SQL*Plus
├── password    # Change password
└── clean       # Clean data (destructive)
```

### SQL Scripts

#### Setup Scripts (run once)
```
scripts/setup/
├── 01_create_tablespaces.sql    # Custom tablespaces
└── 02_create_app_user.sql       # Application user
```

#### Startup Scripts (every start)
```
scripts/startup/
└── 01_startup_checks.sql        # Health checks
```

---

## Quick Search by Topic

### Connection
- **SQL*Plus:** [README.md](README.md#connecting-to-the-database)
- **Java:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#java-jdbc)
- **Python:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#python-cx_oracle)
- **Node.js:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#nodejs-node-oracledb)
- **.NET:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#net-oraclemanageddataaccess)

### Data
- **Persistence:** [README.md](README.md#data-persistence)
- **Backups:** [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#backup-and-restore)
- **Volumes:** [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#basic-management-commands)
- **Migration:** [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#data-migration)

### Configuration
- **Environment variables:** [.env.example](.env.example)
- **Character set:** [README.md](README.md#advanced-configuration)
- **Archive log:** [README.md](README.md#advanced-configuration)
- **Custom scripts:** [scripts/README.md](scripts/README.md)

### Troubleshooting
- **Common issues:** [README.md](README.md#troubleshooting)
- **Volumes:** [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#troubleshooting)
- **Connections:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#troubleshooting)

---

## Project Statistics

```
Total files:               15+
Documentation lines:       ~2000+
Code examples:             30+
Languages covered:         7+ (Java, Python, Node.js, .NET, PHP, Go, SQL)
Management scripts:        1 PowerShell + 3 SQL
Docker configurations:     1 consolidated file
```

---

## Knowledge Levels

### Beginner
**Read first:**
1. [README.md](README.md) - In full
2. [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md) - Your language
3. Run: `docker-compose up -d`

### Intermediate
**Explore:**
1. [scripts/README.md](scripts/README.md) - Custom scripts
2. [manage.ps1](manage.ps1) - Automation
3. [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md) - Data management

### Advanced
**Go deeper into:**
1. [docker-compose.yml](docker-compose.yml) - Customization via .env
2. [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md) - Automated backups
3. [CONTRIBUTING.md](CONTRIBUTING.md) - Contributing to the project

---

## Typical Workflows

### Workflow 1: Local Development
```mermaid
graph LR
    A[Clone Repo] --> B[docker-compose up]
    B --> C[Connect App]
    C --> D[Develop]
    D --> E[docker-compose down]
```

### Workflow 2: CI/CD
```mermaid
graph LR
    A[Pipeline Start] --> B[Docker Compose Up]
    B --> C[Run Scripts]
    C --> D[Execute Tests]
    D --> E[Teardown]
```

### Workflow 3: Production
```mermaid
graph LR
    A[Deploy] --> B[Configure .env]
    B --> C[Mount Scripts]
    C --> D[Start Container]
    D --> E[Health Check]
    E --> F[Monitor]
```

---

## Need Help?

| Question | Where to Find the Answer |
|----------|---------------------------|
| How do I start the database? | [README.md](README.md#quick-start) |
| How do I connect from Python? | [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#python-cx_oracle) |
| How do I make a backup? | [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#create-a-backup) |
| How do I add scripts? | [scripts/README.md](scripts/README.md#setup-scripts) |
| How do I contribute? | [CONTRIBUTING.md](CONTRIBUTING.md) |
| The container won't start | [README.md](README.md#troubleshooting) |
| What license does it have? | [LICENSE.md](LICENSE.md) |

---

## Suggested Next Steps

After reading this document:

1. **New users:** Read [README.md](README.md) from start to finish
2. **Developers:** Consult [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md)
3. **Administrators:** Review [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md)
4. **Contributors:** Read [CONTRIBUTING.md](CONTRIBUTING.md)

---

**Tip:** Bookmark this file for quick reference!
