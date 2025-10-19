# Scripts de Inicialización y Startup

Esta carpeta contiene scripts personalizados que se ejecutan automáticamente en diferentes momentos del ciclo de vida de la base de datos Oracle.

## 📁 Estructura

```
scripts/
├── setup/      # Scripts ejecutados UNA VEZ después de crear la base de datos
└── startup/    # Scripts ejecutados CADA VEZ que inicia el contenedor
```

## 🔧 Scripts de Setup

Los scripts en la carpeta [`setup/`](setup/) se ejecutan **una sola vez** después de que la base de datos se crea por primera vez.

### Scripts Incluidos

#### [01_create_tablespaces.sql](setup/01_create_tablespaces.sql)
Crea tablespaces personalizados para la aplicación:
- `APP_DATA` - Para datos de la aplicación
- `APP_INDEXES` - Para índices

#### [02_create_dev_user.sql](setup/02_create_dev_user.sql) ⭐ PRINCIPAL
Crea un usuario de desarrollo completo con:
- **Usuario:** `devuser`
- **Password:** `DevPassword123`
- **Permisos:** Acceso COMPLETO a todo (ideal para desarrollo)
- **Schema de prueba pre-configurado:**
  - Tablas: DEPARTMENTS, EMPLOYEES, PROJECTS, EMPLOYEE_PROJECTS
  - Vistas: V_EMPLOYEE_DETAILS, V_PROJECT_ASSIGNMENTS
  - Procedimientos: ADD_EMPLOYEE, GET_EMPLOYEE_COUNT
  - Triggers: Actualización automática de timestamps
  - Datos de ejemplo: 4 departamentos, 4 empleados, 3 proyectos
  - Secuencias e índices para performance

**✅ Perfecto para:** Desarrollo, testing, demos, aprendizaje
**⚠️ No usar en producción:** Tiene permisos muy amplios

### Uso

Los scripts se ejecutan en orden alfabético. Para agregar tus propios scripts:

1. Crea un archivo `.sql` o `.sh` en la carpeta `setup/`
2. Usa nombres con prefijo numérico para controlar el orden (ej: `03_mi_script.sql`)
3. El script se ejecutará automáticamente la próxima vez que se cree la base de datos

**Ejemplo:**

```sql
-- scripts/setup/03_create_my_schema.sql
ALTER SESSION SET CONTAINER = FREEPDB1;

CREATE TABLE devuser.my_table (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(100)
);
```

---

## 🚀 Scripts de Startup

Los scripts en la carpeta [`startup/`](startup/) se ejecutan **cada vez** que el contenedor inicia.

### Scripts Incluidos

#### [00_configure_listener.sh](startup/00_configure_listener.sh) ⭐ IMPORTANTE
Configura el Oracle Listener para aceptar conexiones remotas:
- Inicia el listener si no está corriendo
- Configura `listener.ora` para escuchar en 0.0.0.0:1521
- Configura `tnsnames.ora` para FREE y FREEPDB1
- Habilita conexiones desde fuera del contenedor
- Recarga el listener con la nueva configuración

**⚠️ Sin este script, no podrás conectarte desde fuera del contenedor**

#### [01_startup_checks.sql](startup/01_startup_checks.sql)
Realiza verificaciones de salud al iniciar:
- Información de la base de datos
- Estado de la instancia
- Estado de los PDBs
- Uso de tablespaces

### Uso

Ideal para:
- Verificaciones de salud
- Inicialización de tablas temporales
- Limpieza de datos antiguos
- Configuración de parámetros de sesión

**Ejemplo:**

```sql
-- scripts/startup/02_cleanup_temp_data.sql
ALTER SESSION SET CONTAINER = FREEPDB1;

-- Limpiar datos temporales más antiguos que 7 días
DELETE FROM devuser.temp_logs 
WHERE created_date < SYSDATE - 7;

COMMIT;
```

---

## 📝 Tipos de Scripts Soportados

### Scripts SQL (`.sql`)
```sql
-- Conectarse al PDB
ALTER SESSION SET CONTAINER = FREEPDB1;

-- Tu código SQL aquí
CREATE TABLE...
INSERT INTO...
```

### Scripts Shell (`.sh`)
```bash
#!/bin/bash
# Tu código shell aquí
sqlplus / as sysdba << EOF
  -- Comandos SQL
  SELECT * FROM dual;
EOF
```

⚠️ **Importante:** Los scripts shell deben tener permisos de ejecución

---

## 🔄 Activar los Scripts en Docker Compose

Para que los scripts se ejecuten, debes descomentar las líneas correspondientes en `docker-compose.yml`:

```yaml
volumes:
  - oracle-data:/opt/oracle/oradata
  
  # Descomentar estas líneas:
  - ./scripts/setup:/opt/oracle/scripts/setup
  - ./scripts/startup:/opt/oracle/scripts/startup
```

---

## 💡 Mejores Prácticas

1. **Nomenclatura:** Usa prefijos numéricos para controlar el orden de ejecución
   - `01_first.sql`, `02_second.sql`, etc.

2. **Idempotencia (Setup):** Los scripts de setup deben ser idempotentes
   ```sql
   -- Mal
   CREATE TABLE my_table ...;
   
   -- Bien
   BEGIN
       EXECUTE IMMEDIATE 'CREATE TABLE my_table ...';
   EXCEPTION
       WHEN OTHERS THEN
           IF SQLCODE = -955 THEN NULL; -- Table already exists
           ELSE RAISE;
           END IF;
   END;
   /
   ```

3. **Manejo de Errores:** Incluye manejo de errores apropiado
   ```sql
   WHENEVER SQLERROR EXIT SQL.SQLCODE
   ```

4. **Logs:** Incluye mensajes informativos
   ```sql
   SET SERVEROUTPUT ON
   BEGIN
       DBMS_OUTPUT.PUT_LINE('Iniciando script 01_create_tablespaces.sql');
   END;
   /
   ```

5. **Container Context:** Siempre especifica el PDB si es necesario
   ```sql
   ALTER SESSION SET CONTAINER = FREEPDB1;
   ```

---

## 🧪 Probar tus Scripts

Antes de agregar scripts al contenedor, pruébalos manualmente:

```powershell
# Copiar script al contenedor
docker cp mi_script.sql oracle-26ai-free:/tmp/

# Ejecutar manualmente
docker exec -it oracle-26ai-free sqlplus / as sysdba @/tmp/mi_script.sql
```

---

## 📚 Ejemplos Adicionales

### Script de Setup: Crear Secuencias

```sql
-- scripts/setup/04_create_sequences.sql
ALTER SESSION SET CONTAINER = FREEPDB1;

CREATE SEQUENCE devuser.user_id_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE devuser.order_id_seq
    START WITH 1000
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;
```

### Script de Startup: Verificar Conectividad

```sql
-- scripts/startup/02_verify_connectivity.sql
SET SERVEROUTPUT ON

BEGIN
    DBMS_OUTPUT.PUT_LINE('=================================');
    DBMS_OUTPUT.PUT_LINE('Database Startup Verification');
    DBMS_OUTPUT.PUT_LINE('=================================');
    DBMS_OUTPUT.PUT_LINE('Timestamp: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('User: ' || USER);
    DBMS_OUTPUT.PUT_LINE('Database: ' || SYS_CONTEXT('USERENV', 'DB_NAME'));
    DBMS_OUTPUT.PUT_LINE('=================================');
END;
/
```

---

## 🔙 Volver

- [README Principal](../README.md)
- [Documentación](../docs/)

---

## 🔗 Referencias

- [Oracle Database SQL Language Reference](https://docs.oracle.com/en/database/oracle/oracle-database/23/sqlrf/)
- [Oracle PL/SQL Language Reference](https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/)
