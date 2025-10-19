# Oracle Database 26ai Free - Docker Compose

![Oracle Database](https://img.shields.io/badge/Oracle-26ai%20Free-F80000?style=for-the-badge&logo=oracle&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![License](https://img.shields.io/badge/License-Oracle%20Free-green?style=for-the-badge)

Este proyecto contiene la configuración de Docker Compose para ejecutar Oracle Database 26ai Free.

## 📁 Estructura del Proyecto

> 💡 **Para una vista detallada de la estructura completa del proyecto y guía de navegación, consulta [PROJECT_STRUCTURE.md](docs/PROJECT_STRUCTURE.md)**

```
oracle-26/
├── docker-compose.yml              # Configuración básica de Docker Compose
├── docker-compose.advanced.yml    # Configuración avanzada con variables de entorno
├── .env.example                   # Plantilla de variables de entorno
├── manage.ps1                     # Script PowerShell de gestión
├── CHANGELOG.md                   # Historial de cambios
├── CONTRIBUTING.adoc              # Guía de contribución (AsciiDoc)
├── CODE_OF_CONDUCT.md             # Código de conducta
├── LICENSE.md                     # Información de licencias
├── scripts/
│   ├── README.md                  # Guía de scripts
│   ├── setup/                     # Scripts SQL/SH ejecutados en la creación de BD
│   └── startup/                   # Scripts SQL/SH ejecutados en cada inicio
└── docs/
    ├── README.md                  # Índice de documentación
    ├── CONNECTION_EXAMPLES.md     # Ejemplos de conexión (Java, Python, Node.js, etc.)
    ├── DOCKER_VOLUMES.md          # Guía de gestión de volúmenes Docker
    ├── PROJECT_STRUCTURE.md       # Mapa de navegación del proyecto
    └── RESUMEN_ACTUALIZACION.md   # Resumen de actualizaciones
```

## 📚 Índice

- [✨ Características](#-características)
- [Requisitos Previos](#requisitos-previos)
- [Inicio Rápido](#inicio-rápido)
- [Credenciales de Acceso](#credenciales-de-acceso)
- [Conectarse a la Base de Datos](#conectarse-a-la-base-de-datos)
- [Persistencia de Datos](#persistencia-de-datos)
- [Scripts Personalizados](#scripts-personalizados)
- [Comandos Útiles](#comandos-útiles)
- [Script de Gestión PowerShell](#script-de-gestión-powershell)
- [Configuración Avanzada](#configuración-avanzada)
- [Troubleshooting](#troubleshooting)
- [Documentación Adicional](#documentación-adicional)
- [Notas](#notas)
- [📝 Licencia](#-licencia)

---

---

## ✨ Características

- ✅ **Fácil de usar** - Inicia con un solo comando
- ✅ **Persistencia de datos** - Volúmenes administrados por Docker
- ✅ **Scripts personalizados** - Soporte para scripts de setup y startup
- ✅ **Configuración flexible** - Variables de entorno configurables
- ✅ **Health checks** - Monitoreo automático del estado de la BD
- ✅ **Documentación completa** - Ejemplos para múltiples lenguajes
- ✅ **Script de gestión** - Utilidad PowerShell incluida
- ✅ **Sin limitaciones de recursos** - Asignación flexible de CPU/RAM

## Requisitos Previos

- Docker o Podman instalado
- Al menos 2GB de RAM disponible
- Espacio en disco: ~10GB para la imagen y datos

## Inicio Rápido

### 1. Iniciar el contenedor

```powershell
docker-compose up -d
```

### 2. Ver los logs

```powershell
docker-compose logs -f oracle-db
```

### 3. Esperar a que la base de datos esté lista

La base de datos estará lista cuando veas `STATUS: healthy` en el comando:

```powershell
docker ps
```

Esto puede tomar entre 1-2 minutos si los datos ya existen, o ~10 minutos si es la primera vez.

## Credenciales de Acceso

### 🔑 Usuarios del Sistema (Por Defecto)

- **Usuario SYS**: `sys` / `OraclePassword123` (SYSDBA)
- **Usuario SYSTEM**: `system` / `OraclePassword123` (Administrador)
- **Usuario PDBADMIN**: `pdbadmin` / `OraclePassword123` (Admin del PDB)

### 👨‍💻 Usuario de Desarrollo (Recomendado para pruebas)

- **Usuario**: `devuser`
- **Password**: `DevPassword123`
- **Base de datos**: `FREEPDB1`
- **Permisos**: Acceso completo (CREATE, SELECT, INSERT, UPDATE, DELETE, EXECUTE)
- **Schema de prueba**: Incluye tablas, vistas, procedimientos y datos de ejemplo

**✅ Ventajas de usar DEVUSER:**
- No usar credenciales de administrador para desarrollo
- Schema de prueba pre-configurado con datos de ejemplo
- Permisos completos para desarrollo y testing
- Tablespaces ilimitados

> 📖 **Guía completa:** [DEVUSER_GUIDE.md](docs/DEVUSER_GUIDE.md) - Cómo conectarse, consultas de ejemplo, y más

⚠️ **IMPORTANTE**: Cambia todas las contraseñas en producción editando `ORACLE_PWD` en `docker-compose.yml`

## Conectarse a la Base de Datos

> 📖 **Para ejemplos de conexión con Java, Python, Node.js, .NET, PHP, Go y otras herramientas, consulta [Ejemplos de Conexión](docs/CONNECTION_EXAMPLES.md)**

> ✅ **Conexiones Remotas Habilitadas:** El script `00_configure_listener.sh` se ejecuta automáticamente en cada inicio para configurar el listener y permitir conexiones desde fuera del contenedor.

> 🔥 **Conexiones desde otros equipos:** Si necesitas conectarte desde otro equipo en la red, ejecuta `configure-firewall.ps1` como Administrador para configurar el Firewall de Windows. Ver [LISTENER_TROUBLESHOOTING.md](docs/LISTENER_TROUBLESHOOTING.md#problema-ora-12541-cannot-connect-desde-otro-equipo-en-la-red)

### Desde dentro del contenedor

```powershell
# Como SYSDBA
docker exec -it oracle-26ai-free sqlplus sys/OraclePassword123@FREE as sysdba

# Como SYSTEM
docker exec -it oracle-26ai-free sqlplus system/OraclePassword123@FREE

# Como Usuario de Desarrollo (RECOMENDADO)
docker exec -it oracle-26ai-free sqlplus devuser/DevPassword123@FREEPDB1

# Conectarse al PDB como PDBADMIN
docker exec -it oracle-26ai-free sqlplus pdbadmin/OraclePassword123@FREEPDB1
```

### Desde fuera del contenedor (SQL*Plus, SQL Developer, etc.)

- **Host**: `localhost`
- **Puerto**: `1521`
- **SID/Service Name**: 
  - Para CDB: `FREE`
  - Para PDB: `FREEPDB1`

**Cadenas de conexión:**

```bash
# CDB como SYSDBA
sqlplus sys/OraclePassword123@//localhost:1521/FREE as sysdba

# CDB como SYSTEM
sqlplus system/OraclePassword123@//localhost:1521/FREE

# PDB como Usuario de Desarrollo (RECOMENDADO)
sqlplus devuser/DevPassword123@//localhost:1521/FREEPDB1

# PDB como PDBADMIN
sqlplus pdbadmin/OraclePassword123@//localhost:1521/FREEPDB1
```

## Cambiar la Contraseña

Para cambiar la contraseña de los usuarios SYS, SYSTEM y PDBADMIN:

```powershell
docker exec oracle-26ai-free ./setPassword.sh <nueva_contraseña>
```

## Persistencia de Datos

Los datos de la base de datos se almacenan en un **volumen administrado por Docker** llamado `oracle-data`. Este volumen se crea automáticamente al iniciar el contenedor.

> 📖 **Para información detallada sobre backups, restauración y gestión avanzada de volúmenes, consulta la [Guía de Gestión de Volúmenes Docker](docs/DOCKER_VOLUMES.md)**

### Ver los volúmenes de Docker

```powershell
# Listar todos los volúmenes
docker volume ls

# Inspeccionar el volumen de Oracle
docker volume inspect oracle-26_oracle-data
```

### Hacer backup del volumen

```powershell
# Crear un backup del volumen
docker run --rm -v oracle-26_oracle-data:/data -v ${PWD}:/backup ubuntu tar czf /backup/oracle-backup.tar.gz /data
```

### Restaurar desde backup

```powershell
# Restaurar el volumen desde backup
docker run --rm -v oracle-26_oracle-data:/data -v ${PWD}:/backup ubuntu tar xzf /backup/oracle-backup.tar.gz -C /
```

### Eliminar todos los datos

⚠️ **¡CUIDADO! Esto borra toda la base de datos de forma permanente**

```powershell
# Detener y eliminar el contenedor
docker-compose down

# Eliminar el volumen de datos
docker volume rm oracle-26_oracle-data
```

## Scripts Personalizados

El proyecto incluye scripts que se ejecutan automáticamente:

### Scripts de Startup (✅ YA HABILITADOS)

**Incluidos por defecto:**
- `00_configure_listener.sh` - Configura el listener para conexiones remotas
- `01_startup_checks.sql` - Verificaciones de salud de la base de datos

### Scripts de Setup (se ejecutan una vez después de crear la BD)

**Incluidos por defecto:**
- `01_create_tablespaces.sql` - Crea tablespaces personalizados (APP_DATA, APP_INDEXES)
- `02_create_dev_user.sql` - ⭐ **Crea usuario de desarrollo (DEVUSER) con schema de prueba completo**
  - Usuario con todos los permisos
  - Tablas de ejemplo: DEPARTMENTS, EMPLOYEES, PROJECTS
  - Vistas, procedimientos, triggers
  - Datos de ejemplo pre-cargados

### Agregar tus propios scripts

1. Coloca archivos `.sql` o `.sh` en:
   - `scripts/setup/` - Para ejecución una vez
   - `scripts/startup/` - Para ejecución en cada inicio

2. Los scripts se ejecutan en orden alfabético

3. Para más información, consulta la [Guía de Scripts](scripts/README.md)

## Comandos Útiles

### Usando Docker Compose directamente

```powershell
# Iniciar
docker-compose up -d

# Detener
docker-compose stop

# Detener y eliminar contenedor (datos persisten)
docker-compose down

# Ver logs
docker-compose logs -f

# Reiniciar
docker-compose restart

# Ver estado
docker-compose ps
```

## Script de Gestión PowerShell

El proyecto incluye un script de gestión [`manage.ps1`](manage.ps1) que simplifica las operaciones comunes:

### Uso del Script

```powershell
# Ver ayuda
.\manage.ps1 help

# Iniciar base de datos
.\manage.ps1 start

# Detener base de datos
.\manage.ps1 stop

# Reiniciar base de datos
.\manage.ps1 restart

# Ver estado y salud del contenedor
.\manage.ps1 status

# Ver logs en tiempo real
.\manage.ps1 logs

# Conectarse con SQL*Plus (como SYSTEM)
.\manage.ps1 connect

# Cambiar contraseña de forma segura
.\manage.ps1 password

# Limpiar todos los datos (DESTRUCTIVO)
.\manage.ps1 clean
```

## Configuración Avanzada

### Cambiar el Character Set

Edita en `docker-compose.yml`:

```yaml
- ORACLE_CHARACTERSET=UTF8  # o el que necesites
```

### Deshabilitar Archive Log

Conéctate como SYSDBA y ejecuta:

```sql
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE NOARCHIVELOG;
ALTER DATABASE OPEN;
```

## Troubleshooting

### El contenedor no inicia

1. Verifica los logs: `docker-compose logs`
2. Asegúrate de tener suficiente espacio en disco
3. Verifica que el puerto 1521 no esté en uso

### La base de datos tarda mucho en iniciar

- Primera vez: ~10 minutos (creación de BD)
- Arranques posteriores: 1-2 minutos

### No puedo conectarme desde fuera del contenedor

1. Verifica que el puerto 1521 esté mapeado: `docker ps`
2. Verifica que el firewall permita conexiones al puerto 1521
3. Espera a que el estado sea `healthy`
4. Verifica que el listener esté corriendo:
   ```powershell
   docker exec oracle-26ai-free lsnrctl status
   ```
5. Revisa los logs del script de configuración:
   ```powershell
   docker logs oracle-26ai-free | Select-String "Listener"
   ```
6. Si el listener no responde, reinicia el contenedor:
   ```powershell
   docker-compose restart
   ```

## Documentación Adicional

### 📚 Guías Detalladas

- **[🔧 Scripts de Inicialización](scripts/README.md)** - Guía completa de scripts de setup y startup
- **[📦 Gestión de Volúmenes Docker](docs/DOCKER_VOLUMES.md)** - Backup, restauración y administración de volúmenes
- **[🔌 Ejemplos de Conexión](docs/CONNECTION_EXAMPLES.md)** - Conexiones desde Java, Python, Node.js, .NET, PHP, Go
- **[📝 Índice de Documentación](docs/README.md)** - Índice completo de toda la documentación

### 📊 Información del Proyecto

| Archivo | Descripción |
|---------|-------------|
| [PROJECT_STRUCTURE.md](docs/PROJECT_STRUCTURE.md) | 🗺️ Mapa de navegación completo del proyecto |
| [CHANGELOG.md](CHANGELOG.md) | 📅 Registro de cambios y versiones |
| [CONTRIBUTING.adoc](CONTRIBUTING.adoc) | 🤝 Guía para contribuir al proyecto |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | 📜 Código de conducta de la comunidad |
| [LICENSE.md](LICENSE.md) | ⚖️ Información de licencias y términos de uso |

### 🔗 Recursos Oficiales

- [Documentación Oficial Oracle Database Free](https://oracle.com/database/free)
- [Oracle Container Registry](https://container-registry.oracle.com)
- [Docker Documentation](https://docs.docker.com/)
- [Oracle SQL Developer](https://www.oracle.com/database/sqldeveloper/)

## Notas

- Esta imagen usa **Oracle Linux 8** como base
- El usuario Unix dentro del contenedor es `oracle` (uid: 54321)
- Oracle Enterprise Manager (OEM) DB Express ya no está soportado en 26ai Free
- Usa SQL Developer para administración gráfica

---

## 📝 Licencia y Código de Conducta

Este proyecto contiene configuraciones para Oracle Database 26ai Free, que está sujeto a los [términos de Oracle Free Use](https://www.oracle.com/downloads/licenses/oracle-free-license.html).

Las configuraciones y documentación están disponibles para uso libre. Ver [LICENSE.md](LICENSE.md) para más detalles.

Este proyecto adopta el [Código de Conducta de Contributor Covenant](CODE_OF_CONDUCT.md). Al participar, se espera que cumplas con este código. Para contribuir, consulta nuestra [Guía de Contribución](CONTRIBUTING.adoc).

---

## ⭐ ¿Te resultó útil?

Si este proyecto te ayudó, considera:
- ⭐ Darle una estrella al repositorio
- 👥 Compartirlo con tu equipo
- 📝 Reportar issues o sugerir mejoras
- 💡 Contribuir con ejemplos adicionales

---

**Desarrollado con ❤️ para la comunidad de desarrolladores Oracle**
