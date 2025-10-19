# Oracle Database Connection Examples

Este documento contiene ejemplos de conexión a Oracle Database 26ai Free desde diferentes herramientas y lenguajes de programación.

## Información de Conexión

- **Host**: `localhost`
- **Puerto**: `1521`
- **CDB Service Name**: `FREE`
- **PDB Service Name**: `FREEPDB1`
- **SYS Password**: `OraclePassword123` (SYSDBA)
- **SYSTEM Password**: `OraclePassword123`
- **PDBADMIN Password**: `OraclePassword123`

---

## SQL*Plus

### Desde dentro del contenedor

```bash
# Conectar como SYSDBA
docker exec -it oracle-26ai-free sqlplus sys/OraclePassword123@FREE as sysdba

# Conectar como SYSTEM (CDB)
docker exec -it oracle-26ai-free sqlplus system/OraclePassword123@FREE

# Conectar al PDB
docker exec -it oracle-26ai-free sqlplus pdbadmin/OraclePassword123@FREEPDB1
```

### Desde fuera del contenedor

```bash
# CDB como SYSDBA
sqlplus sys/OraclePassword123@//localhost:1521/FREE as sysdba

# CDB como SYSTEM
sqlplus system/OraclePassword123@//localhost:1521/FREE

# PDB como PDBADMIN
sqlplus pdbadmin/OraclePassword123@//localhost:1521/FREEPDB1
```

---

## SQL Developer

### Configuración de Conexión

1. **Connection Name**: Oracle 26ai Free (CDB)
2. **Username**: `system`
3. **Password**: `OraclePassword123`
4. **Connection Type**: Basic
5. **Hostname**: `localhost`
6. **Port**: `1521`
7. **SID**: `FREE` (o Service Name: `FREE`)

### Para conectar al PDB

1. **Connection Name**: Oracle 26ai Free (PDB)
2. **Username**: `pdbadmin`
3. **Password**: `OraclePassword123`
4. **Connection Type**: Basic
5. **Hostname**: `localhost`
6. **Port**: `1521`
7. **Service Name**: `FREEPDB1`

---

## DBeaver

### Configuración de Conexión

1. **Database**: Oracle
2. **Host**: `localhost`
3. **Port**: `1521`
4. **Database**: `FREE` (para CDB) o `FREEPDB1` (para PDB)
5. **Username**: `system` o `pdbadmin`
6. **Password**: `OraclePassword123`
7. **Connection Type**: SID (para CDB) o Service Name (para PDB)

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

### Instalación

```bash
pip install cx_Oracle
```

### Código de Conexión

```python
import cx_Oracle

# CDB Connection
dsn = cx_Oracle.makedsn('localhost', 1521, service_name='FREE')
connection = cx_Oracle.connect(user='system', password='OraclePassword123', dsn=dsn)

# PDB Connection
dsn = cx_Oracle.makedsn('localhost', 1521, service_name='FREEPDB1')
connection = cx_Oracle.connect(user='pdbadmin', password='OraclePassword123', dsn=dsn)

# Ejecutar query
cursor = connection.cursor()
cursor.execute("SELECT * FROM dual")
for row in cursor:
    print(row)

cursor.close()
connection.close()
```

---

## Python (python-oracledb)

### Instalación (Recomendado - No requiere Oracle Client)

```bash
pip install oracledb
```

### Código de Conexión

```python
import oracledb

# Modo Thin (no requiere Oracle Client)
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

# Ejecutar query
cursor = connection.cursor()
cursor.execute("SELECT * FROM dual")
for row in cursor:
    print(row)

cursor.close()
connection.close()
```

---

## Node.js (node-oracledb)

### Instalación

```bash
npm install oracledb
```

### Código de Conexión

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

### Código de Conexión (C#)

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

### Código de Conexión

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

### Instalación

```bash
go get github.com/sijms/go-ora/v2
```

### Código de Conexión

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

## Verificar Conexión

### Desde PowerShell

```powershell
# Test si el puerto está abierto
Test-NetConnection -ComputerName localhost -Port 1521

# Ver logs del contenedor
docker logs oracle-26ai-free

# Verificar estado del contenedor
docker ps | Select-String oracle
```

### Desde SQL*Plus (query básico)

```sql
-- Verificar versión
SELECT * FROM v$version;

-- Verificar nombre de la base de datos
SELECT name, open_mode FROM v$database;

-- Verificar PDBs
SELECT name, open_mode FROM v$pdbs;

-- Verificar usuarios
SELECT username, account_status FROM dba_users WHERE username IN ('SYS', 'SYSTEM', 'PDBADMIN');
```

---

## Troubleshooting

### Error: ORA-12541: TNS:no listener

- Verifica que el contenedor esté corriendo: `docker ps`
- Verifica que el puerto 1521 esté mapeado: `docker port oracle-26ai-free`
- Espera a que el estado sea `healthy`: `docker ps`

### Error: ORA-01017: invalid username/password

- Verifica la contraseña en `docker-compose.yml`
- Cambia la contraseña: `docker exec oracle-26ai-free ./setPassword.sh NewPassword`

### Error: ORA-12514: TNS:listener does not currently know of service

- Usa el service name correcto: `FREE` para CDB, `FREEPDB1` para PDB
- Verifica los servicios disponibles:
  ```bash
  docker exec oracle-26ai-free lsnrctl status
  ```

---

## Recursos Adicionales

- [Oracle Database Free Documentation](https://www.oracle.com/database/free/get-started/)
- [Oracle JDBC Documentation](https://docs.oracle.com/en/database/oracle/oracle-database/23/jjdbc/)
- [python-oracledb Documentation](https://python-oracledb.readthedocs.io/)
- [node-oracledb Documentation](https://oracle.github.io/node-oracledb/)
