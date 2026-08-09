# Oracle Database Connection Examples

This document contains examples for connecting to Oracle Database 26ai Free from different tools and programming languages.

## Connection Information

- **Host**: `localhost`
- **Port**: `1521`
- **CDB Service Name**: `FREE`
- **PDB Service Name**: `FREEPDB1`
- **SYS Password**: `OraclePassword123` (SYSDBA)
- **SYSTEM Password**: `OraclePassword123`
- **PDBADMIN Password**: `OraclePassword123`

---

## SQL*Plus

### From inside the container

```bash
# Connect as SYSDBA
docker exec -it oracle-26ai-free sqlplus sys/OraclePassword123@FREE as sysdba

# Connect as SYSTEM (CDB)
docker exec -it oracle-26ai-free sqlplus system/OraclePassword123@FREE

# Connect to the PDB
docker exec -it oracle-26ai-free sqlplus pdbadmin/OraclePassword123@FREEPDB1
```

### From outside the container

```bash
# CDB as SYSDBA
sqlplus sys/OraclePassword123@//localhost:1521/FREE as sysdba

# CDB as SYSTEM
sqlplus system/OraclePassword123@//localhost:1521/FREE

# PDB as PDBADMIN
sqlplus pdbadmin/OraclePassword123@//localhost:1521/FREEPDB1
```

---

## SQL Developer

### Connection Configuration

1. **Connection Name**: Oracle 26ai Free (CDB)
2. **Username**: `system`
3. **Password**: `OraclePassword123`
4. **Connection Type**: Basic
5. **Hostname**: `localhost`
6. **Port**: `1521`
7. **SID**: `FREE` (or Service Name: `FREE`)

### To connect to the PDB

1. **Connection Name**: Oracle 26ai Free (PDB)
2. **Username**: `pdbadmin`
3. **Password**: `OraclePassword123`
4. **Connection Type**: Basic
5. **Hostname**: `localhost`
6. **Port**: `1521`
7. **Service Name**: `FREEPDB1`

---

## DBeaver

### Connection Configuration

1. **Database**: Oracle
2. **Host**: `localhost`
3. **Port**: `1521`
4. **Database**: `FREE` (for CDB) or `FREEPDB1` (for PDB)
5. **Username**: `system` or `pdbadmin`
6. **Password**: `OraclePassword123`
7. **Connection Type**: SID (for CDB) or Service Name (for PDB)

---

## JDBC Connection Strings

### Java

```java
// CDB Connection
String url = "jdbc:oracle:thin:@localhost:1521:FREE";
String user = "system";
String password = "OraclePassword123";

Connection conn = DriverManager.getConnection(url, user, password);

// PDB Connection (Service Name)
String url = "jdbc:oracle:thin:@//localhost:1521/FREEPDB1";
String user = "pdbadmin";
String password = "OraclePassword123";

Connection conn = DriverManager.getConnection(url, user, password);
```

### Maven Dependency

```xml
<dependency>
    <groupId>com.oracle.database.jdbc</groupId>
    <artifactId>ojdbc11</artifactId>
    <version>23.2.0.0</version>
</dependency>
```

---

## Python (cx_Oracle)

### Installation

```bash
pip install cx_Oracle
```

### Connection Code

```python
import cx_Oracle

# CDB Connection
dsn = cx_Oracle.makedsn('localhost', 1521, service_name='FREE')
connection = cx_Oracle.connect(user='system', password='OraclePassword123', dsn=dsn)

# PDB Connection
dsn = cx_Oracle.makedsn('localhost', 1521, service_name='FREEPDB1')
connection = cx_Oracle.connect(user='pdbadmin', password='OraclePassword123', dsn=dsn)

# Execute query
cursor = connection.cursor()
cursor.execute("SELECT * FROM dual")
for row in cursor:
    print(row)

cursor.close()
connection.close()
```

---

## Python (python-oracledb)

### Installation (Recommended - Does not require Oracle Client)

```bash
pip install oracledb
```

### Connection Code

```python
import oracledb

# Thin mode (does not require Oracle Client)
connection = oracledb.connect(
    user='system',
    password='OraclePassword123',
    host='localhost',
    port=1521,
    service_name='FREE'
)

# PDB Connection
connection = oracledb.connect(
    user='pdbadmin',
    password='OraclePassword123',
    host='localhost',
    port=1521,
    service_name='FREEPDB1'
)

# Execute query
cursor = connection.cursor()
cursor.execute("SELECT * FROM dual")
for row in cursor:
    print(row)

cursor.close()
connection.close()
```

---

## Node.js (node-oracledb)

### Installation

```bash
npm install oracledb
```

### Connection Code

```javascript
const oracledb = require('oracledb');

async function connect() {
    try {
        // CDB Connection
        const connection = await oracledb.getConnection({
            user: 'system',
            password: 'OraclePassword123',
            connectString: 'localhost:1521/FREE'
        });

        // PDB Connection
        // const connection = await oracledb.getConnection({
        //     user: 'pdbadmin',
        //     password: 'OraclePassword123',
        //     connectString: 'localhost:1521/FREEPDB1'
        // });

        const result = await connection.execute('SELECT * FROM dual');
        console.log(result.rows);

        await connection.close();
    } catch (err) {
        console.error(err);
    }
}

connect();
```

---

## .NET (Oracle.ManagedDataAccess)

### NuGet Package

```bash
dotnet add package Oracle.ManagedDataAccess.Core
```

### Connection Code (C#)

```csharp
using Oracle.ManagedDataAccess.Client;

// CDB Connection
string connectionString = "User Id=system;Password=OraclePassword123;Data Source=localhost:1521/FREE";

// PDB Connection
// string connectionString = "User Id=pdbadmin;Password=OraclePassword123;Data Source=localhost:1521/FREEPDB1";

using (OracleConnection connection = new OracleConnection(connectionString))
{
    connection.Open();
    
    OracleCommand command = new OracleCommand("SELECT * FROM dual", connection);
    OracleDataReader reader = command.ExecuteReader();
    
    while (reader.Read())
    {
        Console.WriteLine(reader[0]);
    }
    
    reader.Close();
}
```

---

## PHP (PDO)

### Connection Code

```php
<?php
try {
    // CDB Connection
    $dsn = "oci:dbname=//localhost:1521/FREE";
    $username = "system";
    $password = "OraclePassword123";
    
    // PDB Connection
    // $dsn = "oci:dbname=//localhost:1521/FREEPDB1";
    // $username = "pdbadmin";
    
    $conn = new PDO($dsn, $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    $stmt = $conn->query("SELECT * FROM dual");
    $result = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    print_r($result);
    
} catch(PDOException $e) {
    echo "Connection failed: " . $e->getMessage();
}
?>
```

---

## Go (go-ora)

### Installation

```bash
go get github.com/sijms/go-ora/v2
```

### Connection Code

```go
package main

import (
    "database/sql"
    "fmt"
    _ "github.com/sijms/go-ora/v2"
)

func main() {
    // CDB Connection
    connStr := "oracle://system:OraclePassword123@localhost:1521/FREE"
    
    // PDB Connection
    // connStr := "oracle://pdbadmin:OraclePassword123@localhost:1521/FREEPDB1"
    
    db, err := sql.Open("oracle", connStr)
    if err != nil {
        panic(err)
    }
    defer db.Close()
    
    var result string
    err = db.QueryRow("SELECT 'Hello from Oracle' FROM dual").Scan(&result)
    if err != nil {
        panic(err)
    }
    
    fmt.Println(result)
}
```

---

## Spring Boot (application.properties)

```properties
# CDB Connection
spring.datasource.url=jdbc:oracle:thin:@localhost:1521:FREE
spring.datasource.username=system
spring.datasource.password=OraclePassword123
spring.datasource.driver-class-name=oracle.jdbc.OracleDriver

# PDB Connection
# spring.datasource.url=jdbc:oracle:thin:@//localhost:1521/FREEPDB1
# spring.datasource.username=pdbadmin
```

### application.yml

```yaml
spring:
  datasource:
    # CDB
    url: jdbc:oracle:thin:@localhost:1521:FREE
    username: system
    password: OraclePassword123
    driver-class-name: oracle.jdbc.OracleDriver
    
    # PDB
    # url: jdbc:oracle:thin:@//localhost:1521/FREEPDB1
    # username: pdbadmin
```

---

## Verify Connection

### From PowerShell

```powershell
# Test if the port is open
Test-NetConnection -ComputerName localhost -Port 1521

# View container logs
docker logs oracle-26ai-free

# Verify container status
docker ps | Select-String oracle
```

### From SQL*Plus (basic query)

```sql
-- Verify version
SELECT * FROM v$version;

-- Verify database name
SELECT name, open_mode FROM v$database;

-- Verify PDBs
SELECT name, open_mode FROM v$pdbs;

-- Verify users
SELECT username, account_status FROM dba_users WHERE username IN ('SYS', 'SYSTEM', 'PDBADMIN');
```

---

## Troubleshooting

### Error: ORA-12541: TNS:no listener

- Verify the container is running: `docker ps`
- Verify port 1521 is mapped: `docker port oracle-26ai-free`
- Wait until the status is `healthy`: `docker ps`

### Error: ORA-01017: invalid username/password

- Verify the password in `docker-compose.yml`
- Change the password: `docker exec oracle-26ai-free ./setPassword.sh NewPassword`

### Error: ORA-12514: TNS:listener does not currently know of service

- Use the correct service name: `FREE` for CDB, `FREEPDB1` for PDB
- Verify available services:
  ```bash
  docker exec oracle-26ai-free lsnrctl status
  ```

---

## Additional Resources

- [Oracle Database Free Documentation](https://www.oracle.com/database/free/get-started/)
- [Oracle JDBC Documentation](https://docs.oracle.com/en/database/oracle/oracle-database/23/jjdbc/)
- [python-oracledb Documentation](https://python-oracledb.readthedocs.io/)
- [node-oracledb Documentation](https://oracle.github.io/node-oracledb/)
