# Guía Rápida - Usuario de Desarrollo (DEVUSER)

## 🚀 Usuario Creado Exitosamente

El usuario de desarrollo ha sido configurado con éxito:

```
Usuario: devuser
Password: DevPassword123
Base de datos: FREEPDB1
Conexión: devuser/DevPassword123@//localhost:1521/FREEPDB1
```

---

## 📊 Schema de Prueba Incluido

### Tablas Creadas:

1. **DEPARTMENTS** (4 registros)
   - Departamentos: Engineering, Sales, Marketing, HR
   
2. **EMPLOYEES** (4 registros)
   - Empleados con información completa

3. **PROJECTS** (3 proyectos)
   - Database Migration, Mobile App, Cloud Migration
   
4. **EMPLOYEE_PROJECTS**
   - Relación empleados-proyectos

### Vistas:
- `V_EMPLOYEE_DETAILS` - Vista combinada de empleados y departamentos
- `V_PROJECT_ASSIGNMENTS` - Vista de asignaciones de proyectos

### Procedimientos:
- `ADD_EMPLOYEE` - Agregar nuevos empleados
- `GET_EMPLOYEE_COUNT` - Contar empleados

### Triggers:
- Actualización automática de timestamps en UPDATE

---

## 🔌 Conectarse

### Desde fuera del contenedor:

```bash
# SQL*Plus
sqlplus devuser/DevPassword123@//localhost:1521/FREEPDB1

# Java JDBC
jdbc:oracle:thin:@//localhost:1521/FREEPDB1

# Python
connection = oracledb.connect(
    user='devuser',
    password='DevPassword123',
    host='localhost',
    port=1521,
    service_name='FREEPDB1'
)
```

### Desde dentro del contenedor:

```powershell
docker exec -it oracle-26ai-free sqlplus devuser/DevPassword123@FREEPDB1
```

---

## 🧪 Consultas de Prueba

```sql
-- Ver todos los empleados con su departamento
SELECT * FROM V_EMPLOYEE_DETAILS;

-- Ver asignaciones de proyectos
SELECT * FROM V_PROJECT_ASSIGNMENTS;

-- Contar empleados
SELECT GET_EMPLOYEE_COUNT() AS total_employees FROM DUAL;

-- Agregar un nuevo empleado
EXEC ADD_EMPLOYEE('Carlos', 'Martinez', 'carlos.martinez@company.com', 1, 75000);

-- Ver estadísticas
SELECT 
    (SELECT COUNT(*) FROM DEPARTMENTS) AS departments,
    (SELECT COUNT(*) FROM EMPLOYEES) AS employees,
    (SELECT COUNT(*) FROM PROJECTS) AS projects
FROM DUAL;
```

---

## ⚠️ Nota Importante

Si la base de datos YA EXISTÍA antes de agregar el script `02_create_dev_user.sql`, necesitas ejecutarlo manualmente:

### Opción 1: Ejecutar manualmente (una vez)

```powershell
docker exec oracle-26ai-free bash -c 'sqlplus sys/OraclePassword123@FREE as sysdba @/opt/oracle/scripts/setup/02_create_dev_user.sql'
```

### Opción 2: Recrear el volumen (borra todos los datos)

```powershell
docker-compose down
docker volume rm oracle-26_oracle-data
docker-compose up -d
```

**⏱️ Espera ~10 minutos** para que la base de datos se cree desde cero y ejecute todos los scripts de setup automáticamente.

---

## 🔐 Permisos del Usuario DEVUSER

El usuario tiene permisos COMPLETOS para desarrollo:

- ✅ CREATE, ALTER, DROP de todos los objetos
- ✅ SELECT, INSERT, UPDATE, DELETE en cualquier tabla
- ✅ EXECUTE en cualquier procedimiento
- ✅ DEBUG de sesiones y procedimientos
- ✅ UNLIMITED TABLESPACE
- ✅ Roles: CONNECT, RESOURCE

**⚠️ NO usar en producción** - Solo para desarrollo y pruebas

---

## 📋 Verificar Estado

```powershell
# Verificar que el usuario existe
docker exec oracle-26ai-free bash -c 'echo "SELECT username, account_status FROM dba_users WHERE username = '\''DEVUSER'\'';" | sqlplus -s sys/OraclePassword123@FREE as sysdba'

# Ver tablas del usuario
docker exec oracle-26ai-free bash -c 'echo "SELECT table_name FROM user_tables ORDER BY table_name;" | sqlplus -s devuser/DevPassword123@FREEPDB1'

# Ver privilegios
docker exec oracle-26ai-free bash -c 'echo "SELECT COUNT(*) AS privilege_count FROM dba_sys_privs WHERE grantee = '\''DEVUSER'\'';" | sqlplus -s sys/OraclePassword123@FREE as sysdba'
```

---

## 🎯 Uso Recomendado

### Para Desarrollo:
```sql
-- Usa DEVUSER en lugar de SYS/SYSTEM
sqlplus devuser/DevPassword123@//localhost:1521/FREEPDB1
```

### Para Administración:
```sql
-- Usa SYS solo cuando necesites permisos de administrador
sqlplus sys/OraclePassword123@//localhost:1521/FREE as sysdba
```

---

## 📚 Recursos

- Schema completo en: `/opt/oracle/scripts/setup/02_create_dev_user.sql`
- Documentación: `docs/CONNECTION_EXAMPLES.md`
- Más ejemplos: `scripts/README.md`
