# Estructura del Proyecto Oracle Database 26ai Free

## 📊 Vista General

```
oracle-26/
│
├── 🐳 Archivos Docker
│   ├── docker-compose.yml              # Configuración básica y recomendada
│   └── docker-compose.advanced.yml     # Configuración con variables de entorno
│
├── ⚙️ Configuración
│   ├── .env.example                    # Plantilla de variables de entorno
│   └── .gitignore                      # Archivos excluidos de Git
│
├── 🔧 Scripts de Gestión
│   └── manage.ps1                      # Utilidad PowerShell (start, stop, logs, etc.)
│
├── 📝 Scripts de Base de Datos
│   └── scripts/
│       ├── README.md                   # Guía de scripts
│       ├── setup/                      # Ejecutados una vez al crear la BD
│       │   ├── 01_create_tablespaces.sql
│       │   └── 02_create_app_user.sql
│       └── startup/                    # Ejecutados cada vez que inicia
│           └── 01_startup_checks.sql
│
├── 📚 Documentación
│   ├── README.md                       # Documentación principal ⭐ INICIO AQUÍ
│   ├── docs/
│   │   ├── README.md                   # Índice de documentación
│   │   ├── CONNECTION_EXAMPLES.md      # Ejemplos: Java, Python, Node.js, etc.
│   │   └── DOCKER_VOLUMES.md           # Gestión de volúmenes y backups
│   │
│   ├── CHANGELOG.md                    # Historial de cambios
│   ├── LICENSE.md                      # Información de licencias
│   └── CONTRIBUTING.md                 # Guía de contribución
│
└── 📄 Este Archivo
    └── PROJECT_STRUCTURE.md            # Navegación del proyecto
```

---

## 🗺️ Mapa de Navegación Rápida

### 🚀 Para Comenzar

| Documento | Propósito | Audiencia |
|-----------|-----------|-----------|
| [README.md](README.md) | **INICIO AQUÍ** - Guía de inicio rápido | Todos |
| [docker-compose.yml](docker-compose.yml) | Configuración Docker lista para usar | Usuarios |

### 📖 Documentación Detallada

| Documento | Contenido | Cuándo Usarlo |
|-----------|-----------|---------------|
| [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md) | Conexiones desde 7+ lenguajes | Conectar tu app a Oracle |
| [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md) | Backups, restauración, migración | Gestionar datos |
| [scripts/README.md](scripts/README.md) | Guía de scripts personalizados | Automatizar tareas |

### 🔧 Desarrollo y Contribución

| Documento | Contenido | Cuándo Usarlo |
|-----------|-----------|---------------|
| [CONTRIBUTING.md](CONTRIBUTING.md) | Cómo contribuir al proyecto | Antes de hacer PR |
| [CHANGELOG.md](CHANGELOG.md) | Historial de versiones | Ver cambios |
| [LICENSE.md](LICENSE.md) | Términos de uso | Cuestiones legales |

---

## 🎯 Casos de Uso Comunes

### Caso 1: "Quiero iniciar Oracle Database rápidamente"

```
1. README.md (sección "Inicio Rápido")
2. docker-compose up -d
3. ¡Listo!
```

### Caso 2: "Necesito conectar mi aplicación Java/Python/Node.js"

```
1. docs/CONNECTION_EXAMPLES.md
2. Buscar tu lenguaje
3. Copiar y adaptar ejemplo
```

### Caso 3: "Quiero hacer backup de mi base de datos"

```
1. docs/DOCKER_VOLUMES.md
2. Sección "Backup y Restauración"
3. Ejecutar comandos
```

### Caso 4: "Necesito ejecutar scripts al iniciar la BD"

```
1. scripts/README.md
2. Crear script en scripts/setup/ o scripts/startup/
3. Descomentar líneas en docker-compose.yml
```

### Caso 5: "Quiero gestionar el contenedor fácilmente"

```
1. manage.ps1 help
2. Usar comandos: start, stop, logs, connect, etc.
```

---

## 📦 Componentes del Proyecto

### 🐳 Docker Compose

#### docker-compose.yml (Recomendado)
```yaml
✅ Configuración básica y probada
✅ Puerto 1521 expuesto
✅ Volumen Docker administrado
✅ Health checks
✅ Sin límites de recursos
```

#### docker-compose.advanced.yml
```yaml
✅ Variables de entorno desde .env
✅ Scripts de setup/startup montados
✅ Labels para organización
✅ Mismas características que básico
```

### 🔧 Script de Gestión (manage.ps1)

```powershell
Comandos disponibles:
├── start       # Iniciar contenedor
├── stop        # Detener contenedor
├── restart     # Reiniciar contenedor
├── status      # Ver estado
├── logs        # Ver logs en tiempo real
├── connect     # Conectar con SQL*Plus
├── password    # Cambiar contraseña
└── clean       # Limpiar datos (destructivo)
```

### 📝 Scripts SQL

#### Setup Scripts (Una vez)
```
scripts/setup/
├── 01_create_tablespaces.sql    # Tablespaces personalizados
└── 02_create_app_user.sql       # Usuario de aplicación
```

#### Startup Scripts (Cada inicio)
```
scripts/startup/
└── 01_startup_checks.sql        # Verificaciones de salud
```

---

## 🔍 Búsqueda Rápida por Tema

### 🔌 Conexión
- **SQL*Plus:** [README.md](README.md#conectarse-a-la-base-de-datos)
- **Java:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#java-jdbc)
- **Python:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#python-cx_oracle)
- **Node.js:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#nodejs-node-oracledb)
- **.NET:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#net-oraclemanagedataaccess)

### 💾 Datos
- **Persistencia:** [README.md](README.md#persistencia-de-datos)
- **Backups:** [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#backup-y-restauración)
- **Volúmenes:** [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#comandos-básicos-de-gestión)
- **Migración:** [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#migración-de-datos)

### ⚙️ Configuración
- **Variables de entorno:** [.env.example](.env.example)
- **Character set:** [README.md](README.md#configuración-avanzada)
- **Archive log:** [README.md](README.md#configuración-avanzada)
- **Scripts personalizados:** [scripts/README.md](scripts/README.md)

### 🔧 Troubleshooting
- **Problemas comunes:** [README.md](README.md#troubleshooting)
- **Volúmenes:** [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#troubleshooting)
- **Conexiones:** [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#troubleshooting)

---

## 📊 Estadísticas del Proyecto

```
Total de archivos:          15+
Líneas de documentación:    ~2000+
Ejemplos de código:         30+
Lenguajes cubiertos:        7+ (Java, Python, Node.js, .NET, PHP, Go, SQL)
Scripts de gestión:         1 PowerShell + 3 SQL
Configuraciones Docker:     2 variantes
```

---

## 🎓 Niveles de Conocimiento

### 👶 Principiante
**Lee primero:**
1. [README.md](README.md) - Completo
2. [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md) - Tu lenguaje
3. Ejecuta: `docker-compose up -d`

### 👨‍💻 Intermedio
**Explora:**
1. [scripts/README.md](scripts/README.md) - Scripts personalizados
2. [manage.ps1](manage.ps1) - Automatización
3. [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md) - Gestión de datos

### 🧙 Avanzado
**Profundiza en:**
1. [docker-compose.advanced.yml](docker-compose.advanced.yml) - Personalización
2. [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md) - Backups automatizados
3. [CONTRIBUTING.md](CONTRIBUTING.md) - Contribuir al proyecto

---

## 🔄 Flujos de Trabajo Típicos

### Flujo 1: Desarrollo Local
```mermaid
graph LR
    A[Clonar Repo] --> B[docker-compose up]
    B --> C[Conectar App]
    C --> D[Desarrollar]
    D --> E[docker-compose down]
```

### Flujo 2: CI/CD
```mermaid
graph LR
    A[Pipeline Start] --> B[Docker Compose Up]
    B --> C[Run Scripts]
    C --> D[Execute Tests]
    D --> E[Teardown]
```

### Flujo 3: Producción
```mermaid
graph LR
    A[Deploy] --> B[Config .env]
    B --> C[Mount Scripts]
    C --> D[Start Container]
    D --> E[Health Check]
    E --> F[Monitor]
```

---

## 🆘 ¿Necesitas Ayuda?

| Pregunta | Dónde Encontrar Respuesta |
|----------|---------------------------|
| ¿Cómo inicio la base de datos? | [README.md](README.md#inicio-rápido) |
| ¿Cómo me conecto desde Python? | [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md#python-cx_oracle) |
| ¿Cómo hago un backup? | [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md#crear-un-backup) |
| ¿Cómo agrego scripts? | [scripts/README.md](scripts/README.md#scripts-de-setup) |
| ¿Cómo contribuyo? | [CONTRIBUTING.md](CONTRIBUTING.md) |
| El contenedor no inicia | [README.md](README.md#troubleshooting) |
| ¿Qué licencia tiene? | [LICENSE.md](LICENSE.md) |

---

## 🌟 Próximos Pasos Sugeridos

Después de leer este documento:

1. **Nuevos usuarios:** Lee [README.md](README.md) de principio a fin
2. **Desarrolladores:** Consulta [docs/CONNECTION_EXAMPLES.md](docs/CONNECTION_EXAMPLES.md)
3. **Administradores:** Revisa [docs/DOCKER_VOLUMES.md](docs/DOCKER_VOLUMES.md)
4. **Contribuidores:** Lee [CONTRIBUTING.md](CONTRIBUTING.md)

---

**💡 Tip:** Guarda este archivo en marcadores para referencia rápida!
