# Quick Guide - Development User (DEVUSER)

## User Created Successfully

The development user has been configured successfully:

```
Username: devuser
Password: DevPassword123
Database: FREEPDB1
Connection: devuser/DevPassword123@//localhost:1521/FREEPDB1
```

---

## Test Schema Included

### Created Tables:

1. **DEPARTMENTS** (4 records)
   - Departments: Engineering, Sales, Marketing, HR
   
2. **EMPLOYEES** (4 records)
   - Employees with complete information

3. **PROJECTS** (3 projects)
   - Database Migration, Mobile App, Cloud Migration
   
4. **EMPLOYEE_PROJECTS**
   - Employee-project relationship

### Views:
- `V_EMPLOYEE_DETAILS` - Combined view of employees and departments
- `V_PROJECT_ASSIGNMENTS` - Project assignments view

### Procedures:
- `ADD_EMPLOYEE` - Add new employees
- `GET_EMPLOYEE_COUNT` - Count employees

### Triggers:
- Automatic timestamp update on UPDATE

---

## Connect

### From outside the container:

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

### From inside the container:

```powershell
docker exec -it oracle-26ai-free sqlplus devuser/DevPassword123@FREEPDB1
```

---

## Test Queries

```sql
-- View all employees with their department
SELECT * FROM V_EMPLOYEE_DETAILS;

-- View project assignments
SELECT * FROM V_PROJECT_ASSIGNMENTS;

-- Count employees
SELECT GET_EMPLOYEE_COUNT() AS total_employees FROM DUAL;

-- Add a new employee
EXEC ADD_EMPLOYEE('Carlos', 'Martinez', 'carlos.martinez@company.com', 1, 75000);

-- View statistics
SELECT 
    (SELECT COUNT(*) FROM DEPARTMENTS) AS departments,
    (SELECT COUNT(*) FROM EMPLOYEES) AS employees,
    (SELECT COUNT(*) FROM PROJECTS) AS projects
FROM DUAL;
```

---

## Important Note

If the database ALREADY EXISTED before adding the `02_create_dev_user.sql` script, you need to run it manually:

### Option 1: Run manually (once)

```powershell
docker exec oracle-26ai-free bash -c 'sqlplus sys/OraclePassword123@FREE as sysdba @/opt/oracle/scripts/setup/02_create_dev_user.sql'
```

### Option 2: Recreate the volume (deletes all data)

```powershell
docker-compose down
docker volume rm oracle-26ai-free_oracle-data
docker-compose up -d
```

**Wait ~10 minutes** for the database to be created from scratch and automatically run all setup scripts.

---

## DEVUSER Permissions

The user has FULL permissions for development:

- CREATE, ALTER, DROP of all objects
- SELECT, INSERT, UPDATE, DELETE on any table
- EXECUTE on any procedure
- DEBUG sessions and procedures
- UNLIMITED TABLESPACE
- Roles: CONNECT, RESOURCE

**Do NOT use in production** - For development and testing only

---

## Verify Status

```powershell
# Verify the user exists
docker exec oracle-26ai-free bash -c 'echo "SELECT username, account_status FROM dba_users WHERE username = '\''DEVUSER'\'';" | sqlplus -s sys/OraclePassword123@FREE as sysdba'

# View user tables
docker exec oracle-26ai-free bash -c 'echo "SELECT table_name FROM user_tables ORDER BY table_name;" | sqlplus -s devuser/DevPassword123@FREEPDB1'

# View privileges
docker exec oracle-26ai-free bash -c 'echo "SELECT COUNT(*) AS privilege_count FROM dba_sys_privs WHERE grantee = '\''DEVUSER'\'';" | sqlplus -s sys/OraclePassword123@FREE as sysdba'
```

---

## Recommended Usage

### For Development:
```sql
-- Use DEVUSER instead of SYS/SYSTEM
sqlplus devuser/DevPassword123@//localhost:1521/FREEPDB1
```

### For Administration:
```sql
-- Use SYS only when you need administrator privileges
sqlplus sys/OraclePassword123@//localhost:1521/FREE as sysdba
```

---

## Resources

- Full schema at: `/opt/oracle/scripts/setup/02_create_dev_user.sql`
- Documentation: `docs/CONNECTION_EXAMPLES.md`
- More examples: `scripts/README.md`
