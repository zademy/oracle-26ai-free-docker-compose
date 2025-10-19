# Changelog

Todos los cambios notables en este proyecto serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/).

## [1.0.0] - 2025-10-19

### ✨ Añadido

#### Configuración Docker
- `docker-compose.yml` - Configuración básica de Docker Compose
- `docker-compose.advanced.yml` - Configuración avanzada con variables de entorno
- `.env.example` - Plantilla de variables de entorno
- `.gitignore` - Exclusión de archivos sensibles

#### Scripts de Gestión
- `manage.ps1` - Script PowerShell para gestión del contenedor
  - Comandos: start, stop, restart, status, logs, connect, password, clean

#### Scripts de Inicialización
- `scripts/setup/01_create_tablespaces.sql` - Creación de tablespaces personalizados
- `scripts/setup/02_create_dev_user.sql` - Creación de usuario de desarrollo con schema completo
- `scripts/startup/00_configure_listener.sh` - Configuración de listener para conexiones remotas
- `scripts/startup/01_startup_checks.sql` - Verificaciones de salud al inicio

#### Documentación
- `README.md` - Documentación principal con inicio rápido
- `docs/CONNECTION_EXAMPLES.md` - Ejemplos de conexión para múltiples lenguajes
  - Java, Python, Node.js, .NET, PHP, Go, Spring Boot
- `docs/DOCKER_VOLUMES.md` - Guía completa de gestión de volúmenes
- `docs/README.md` - Índice de documentación
- `scripts/README.md` - Guía de scripts de inicialización
- `CHANGELOG.md` - Registro de cambios

### 🔧 Configuraciones

#### Base de Datos
- Puerto expuesto: 1521
- Servicios: FREE (CDB), FREEPDB1 (PDB)
- Usuarios: SYS, SYSTEM, PDBADMIN
- Character set: AL32UTF8
- Archive log: Habilitado
- Force logging: Habilitado

#### Docker
- Imagen: `container-registry.oracle.com/database/free:latest`
- Volumen administrado por Docker: `oracle-data`
- Health checks configurados
- Red tipo bridge
- Sin limitaciones de recursos (CPU/RAM)
- Shared memory: 1GB

### 📋 Características Principales

- ✅ Persistencia de datos con volúmenes Docker
- ✅ Scripts personalizados de setup y startup
- ✅ Configuración mediante variables de entorno
- ✅ Health checks automáticos
- ✅ Backup y restauración documentados
- ✅ Ejemplos de conexión para 7+ lenguajes
- ✅ Script de gestión PowerShell
- ✅ Documentación completa en español

---

## Tipos de Cambios

- `✨ Añadido` - Para nuevas funcionalidades
- `🔧 Cambiado` - Para cambios en funcionalidades existentes
- `⚠️ Deprecado` - Para funcionalidades que se eliminarán pronto
- `🗑️ Eliminado` - Para funcionalidades eliminadas
- `🐛 Corregido` - Para corrección de errores
- `🔒 Seguridad` - Para vulnerabilidades de seguridad
