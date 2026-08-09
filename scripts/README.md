# Initialization and Startup Scripts

This folder contains custom scripts that run automatically at different points in the Oracle database lifecycle.

## Structure

```
scripts/
├── setup/      # Scripts run ONCE after the database is created
└── startup/    # Scripts run EVERY TIME the container starts
```

## Setup Scripts

Scripts in the [`setup/`](setup/) folder run **only once** after the database is created for the first time.

### Included Scripts

#### [01_create_tablespaces.sql](setup/01_create_tablespaces.sql)
Creates custom tablespaces for the application:
- `APP_DATA` - For application data
- `APP_INDEXES` - For indexes

#### [02_create_dev_user.sql](setup/02_create_dev_user.sql) - MAIN
Creates a complete development user with:
- **User:** `devuser`
- **Password:** `DevPassword123`
- **Permissions:** FULL access to everything (ideal for development)
- **Pre-configured test schema:**
  - Tables: DEPARTMENTS, EMPLOYEES, PROJECTS, EMPLOYEE_PROJECTS
  - Views: V_EMPLOYEE_DETAILS, V_PROJECT_ASSIGNMENTS
  - Procedures: ADD_EMPLOYEE, GET_EMPLOYEE_COUNT
  - Triggers: Automatic timestamp updates
  - Sample data: 4 departments, 4 employees, 3 projects
  - Sequences and indexes for performance

**Perfect for:** Development, testing, demos, learning
**Do not use in production:** It has very broad permissions

### Usage

Scripts run in alphabetical order. To add your own scripts:

1. Create a `.sql` or `.sh` file in the `setup/` folder
2. Use names with a numeric prefix to control order (e.g. `03_my_script.sql`)
3. The script will run automatically the next time the database is created

**Example:**

```sql
-- scripts/setup/03_create_my_schema.sql
ALTER SESSION SET CONTAINER = FREEPDB1;

CREATE TABLE devuser.my_table (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(100)
);
```

---

## Startup Scripts

Scripts in the [`startup/`](startup/) folder run **every time** the container starts.

### Included Scripts

#### [00_configure_listener.sh](startup/00_configure_listener.sh) - IMPORTANT
Configures the Oracle Listener to accept remote connections:
- Starts the listener if it is not running
- Configures `listener.ora` to listen on 0.0.0.0:1521
- Configures `tnsnames.ora` for FREE and FREEPDB1
- Enables connections from outside the container
- Reloads the listener with the new configuration

**Without this script, you will not be able to connect from outside the container**

#### [01_startup_checks.sql](startup/01_startup_checks.sql)
Performs health checks on startup:
- Database information
- Instance status
- PDB status
- Tablespace usage

### Usage

Ideal for:
- Health checks
- Temporary table initialization
- Cleaning up old data
- Session parameter configuration

**Example:**

```sql
-- scripts/startup/02_cleanup_temp_data.sql
ALTER SESSION SET CONTAINER = FREEPDB1;

-- Clean up temporary data older than 7 days
DELETE FROM devuser.temp_logs 
WHERE created_date < SYSDATE - 7;

COMMIT;
```

---

## Supported Script Types

### SQL Scripts (`.sql`)
```sql
-- Connect to the PDB
ALTER SESSION SET CONTAINER = FREEPDB1;

-- Your SQL code here
CREATE TABLE...
INSERT INTO...
```

### Shell Scripts (`.sh`)
```bash
#!/bin/bash
# Your shell code here
sqlplus / as sysdba << EOF
  -- SQL commands
  SELECT * FROM dual;
EOF
```

**Important:** Shell scripts must have execute permissions

---

## Enable Scripts in Docker Compose

The scripts are mounted read-only in `docker-compose.yml`:

```yaml
volumes:
  - oracle-data:/opt/oracle/oradata

  # Script mounts (enabled by default):
  - ./scripts/setup:/opt/oracle/scripts/setup:ro
  - ./scripts/startup:/opt/oracle/scripts/startup:ro
```

---

## Best Practices

1. **Naming:** Use numeric prefixes to control execution order
   - `01_first.sql`, `02_second.sql`, etc.

2. **Idempotency (Setup):** Setup scripts should be idempotent
   ```sql
   -- Bad
   CREATE TABLE my_table ...;
   
   -- Good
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

3. **Error Handling:** Include appropriate error handling
   ```sql
   WHENEVER SQLERROR EXIT SQL.SQLCODE
   ```

4. **Logs:** Include informative messages
   ```sql
   SET SERVEROUTPUT ON
   BEGIN
       DBMS_OUTPUT.PUT_LINE('Starting script 01_create_tablespaces.sql');
   END;
   /
   ```

5. **Container Context:** Always specify the PDB when needed
   ```sql
   ALTER SESSION SET CONTAINER = FREEPDB1;
   ```

---

## Test Your Scripts

Before adding scripts to the container, test them manually:

```powershell
# Copy script to the container
docker cp my_script.sql oracle-26ai-free:/tmp/

# Run manually
docker exec -it oracle-26ai-free sqlplus / as sysdba @/tmp/my_script.sql
```

---

## Additional Examples

### Setup Script: Create Sequences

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

### Startup Script: Verify Connectivity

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

## Back

- [Main README](../README.md)
- [Documentation](../docs/)

---

## References

- [Oracle Database SQL Language Reference](https://docs.oracle.com/en/database/oracle/oracle-database/23/sqlrf/)
- [Oracle PL/SQL Language Reference](https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/)
