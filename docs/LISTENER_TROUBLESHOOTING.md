# Verificación de Listener y Conectividad

Este documento te ayuda a verificar que el Oracle Listener está configurado correctamente y que puedes conectarte remotamente.

## 🔍 Verificar Estado del Listener

### Desde PowerShell (fuera del contenedor)

```powershell
# Ver estado del listener
docker exec oracle-26ai-free lsnrctl status

# Ver servicios registrados
docker exec oracle-26ai-free lsnrctl services

# Ver logs del script de configuración
docker logs oracle-26ai-free | Select-String "Listener"
```

### Desde dentro del contenedor

```powershell
# Entrar al contenedor
docker exec -it oracle-26ai-free bash

# Verificar listener
lsnrctl status
lsnrctl services

# Ver configuración del listener
cat /opt/oracle/product/23ai/dbhomeFree/network/admin/listener.ora

# Ver configuración de tnsnames
cat /opt/oracle/product/23ai/dbhomeFree/network/admin/tnsnames.ora
```

## ✅ Salida Esperada

Cuando el listener está correctamente configurado, deberías ver:

```
LSNRCTL for Linux: Version 23.0.0.0.0 - for Oracle Cloud and Engineered Systems on 19-OCT-2025 12:00:00

Connecting to (DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=0.0.0.0)(PORT=1521)))
STATUS of the LISTENER
------------------------
Alias                     LISTENER
Version                   TNSLSNR for Linux: Version 23.0.0.0.0
Start Date                19-OCT-2025 12:00:00
Uptime                    0 days 0 hr. 5 min. 30 sec
Trace Level               off
Security                  ON: Local OS Authentication
SNMP                      OFF
Listener Parameter File   /opt/oracle/product/23ai/dbhomeFree/network/admin/listener.ora
Listener Log File         /opt/oracle/diag/tnslsnr/.../listener/alert/log.xml
Listening Endpoints Summary...
  (DESCRIPTION=(ADDRESS=(PROTOCOL=tcp)(HOST=0.0.0.0)(PORT=1521)))
  (DESCRIPTION=(ADDRESS=(PROTOCOL=ipc)(KEY=EXTPROC1521)))
Services Summary...
Service "FREE" has 1 instance(s).
  Instance "FREE", status READY, has 1 handler(s) for this service...
Service "FREEPDB1" has 1 instance(s).
  Instance "FREE", status READY, has 1 handler(s) for this service...
The command completed successfully
```

**Puntos clave a verificar:**
- ✅ `HOST=0.0.0.0` (no localhost o 127.0.0.1)
- ✅ `PORT=1521`
- ✅ Service "FREE" status READY
- ✅ Service "FREEPDB1" status READY

## 🧪 Probar Conectividad

### 1. Desde el host con SQL*Plus

```powershell
# Probar conexión al CDB
sqlplus system/OraclePassword123@//localhost:1521/FREE

# Probar conexión al PDB
sqlplus pdbadmin/OraclePassword123@//localhost:1521/FREEPDB1
```

### 2. Desde el host con telnet

```powershell
# Verificar que el puerto está abierto
Test-NetConnection -ComputerName localhost -Port 1521
```

**Salida esperada:**
```
ComputerName     : localhost
RemoteAddress    : ::1
RemotePort       : 1521
InterfaceAlias   : Loopback Pseudo-Interface 1
SourceAddress    : ::1
TcpTestSucceeded : True
```

### 3. Desde el host con PowerShell

```powershell
# Test de conexión TCP
$connection = New-Object System.Net.Sockets.TcpClient("localhost", 1521)
if ($connection.Connected) {
    Write-Host "✓ Puerto 1521 está accesible" -ForegroundColor Green
    $connection.Close()
} else {
    Write-Host "✗ Puerto 1521 NO está accesible" -ForegroundColor Red
}
```

## 🔧 Solución de Problemas

### Problema: "ORA-12541: Cannot connect" desde otro equipo en la red

**Síntoma:** No puedes conectarte desde otro equipo usando la IP del servidor (ej: 192.168.50.90)

**Causa:** Firewall de Windows bloqueando conexiones entrantes en el puerto 1521

**Solución Rápida:**

1. **Ejecutar el script de configuración de firewall** (como Administrador):
   ```powershell
   .\configure-firewall.ps1
   ```

2. **Verificar que se creó la regla:**
   ```powershell
   Get-NetFirewallRule -DisplayName "Oracle Database 1521"
   ```

3. **Probar desde el otro equipo:**
   ```bash
   # Probar conectividad TCP
   telnet 192.168.50.90 1521
   
   # O con PowerShell
   Test-NetConnection -ComputerName 192.168.50.90 -Port 1521
   
   # Conectar con SQL*Plus
   sqlplus devuser/DevPassword123@//192.168.50.90:1521/FREEPDB1
   ```

**Diagnóstico paso a paso:**

```powershell
# 1. Verificar que Docker expone el puerto
docker port oracle-26ai-free
# Debe mostrar: 1521/tcp -> 0.0.0.0:1521

# 2. Verificar que el listener escucha en 0.0.0.0
docker exec oracle-26ai-free lsnrctl status
# Debe mostrar: (HOST=0.0.0.0)(PORT=1521)

# 3. Obtener tu IP local
ipconfig | Select-String "IPv4"

# 4. Probar conexión local
Test-NetConnection -ComputerName localhost -Port 1521

# 5. Probar conexión por IP
Test-NetConnection -ComputerName <TU_IP> -Port 1521

# 6. Si falla el paso 5, configurar firewall
.\configure-firewall.ps1
```

### Problema: "No listener" o "Connection refused"

**Causa:** El listener no está corriendo o no está configurado correctamente.

**Solución 1:** Reiniciar el contenedor
```powershell
docker-compose restart
```

**Solución 2:** Verificar logs
```powershell
docker logs oracle-26ai-free
```

**Solución 3:** Ejecutar manualmente el script de configuración
```powershell
docker exec oracle-26ai-free /bin/bash /opt/oracle/scripts/startup/00_configure_listener.sh
```

### Problema: "ORA-12514: TNS:listener does not currently know of service"

**Causa:** El servicio no está registrado con el listener.

**Solución 1:** Verificar servicios
```powershell
docker exec oracle-26ai-free lsnrctl services
```

**Solución 2:** Esperar unos minutos
El registro puede tardar 1-2 minutos después del inicio.

**Solución 3:** Forzar registro
```powershell
docker exec -it oracle-26ai-free sqlplus / as sysdba
SQL> ALTER SYSTEM REGISTER;
SQL> EXIT;

# Verificar nuevamente
docker exec oracle-26ai-free lsnrctl services
```

### Problema: El listener escucha en localhost en lugar de 0.0.0.0

**Causa:** El archivo listener.ora no se aplicó correctamente.

**Solución:** Reconfigurar manualmente
```powershell
# Ejecutar el script de configuración
docker exec oracle-26ai-free /bin/bash /opt/oracle/scripts/startup/00_configure_listener.sh

# Reiniciar listener
docker exec oracle-26ai-free lsnrctl stop
docker exec oracle-26ai-free lsnrctl start
```

### Problema: Firewall bloqueando el puerto 1521

**Causa:** El Firewall de Windows bloquea conexiones entrantes desde otros equipos.

**Síntoma:** `ORA-12541: Cannot connect. No listener at host` desde otro equipo en la red.

**Solución 1: Ejecutar script de configuración de firewall (RECOMENDADO)**

```powershell
# Ejecutar como Administrador
.\configure-firewall.ps1
```

Este script:
- ✅ Crea regla de firewall automáticamente
- ✅ Verifica la configuración
- ✅ Muestra tus direcciones IP
- ✅ Prueba la conectividad

**Solución 2: Configuración manual del firewall**

```powershell
# Ejecutar como Administrador
New-NetFirewallRule -DisplayName "Oracle Database 1521" `
    -Direction Inbound `
    -Protocol TCP `
    -LocalPort 1521 `
    -Action Allow `
    -Profile Any
```

**Solución 3: Usar GUI de Windows Firewall**

1. Abrir "Windows Defender Firewall with Advanced Security"
2. Click en "Inbound Rules" → "New Rule"
3. Seleccionar "Port" → Next
4. TCP, Specific local ports: `1521` → Next
5. Allow the connection → Next
6. Aplicar a: Domain, Private, Public → Next
7. Name: `Oracle Database 1521` → Finish

**Verificar regla creada:**

```powershell
Get-NetFirewallRule -DisplayName "Oracle Database 1521" | Get-NetFirewallPortFilter
```

## 📋 Checklist de Verificación

Usa este checklist para verificar que todo está funcionando:

- [ ] Contenedor está corriendo: `docker ps`
- [ ] Estado es `healthy`: `docker ps` muestra `(healthy)`
- [ ] Puerto 1521 está mapeado: `docker port oracle-26ai-free`
- [ ] Listener está corriendo: `docker exec oracle-26ai-free lsnrctl status`
- [ ] Listener escucha en 0.0.0.0: verificar `Listening Endpoints`
- [ ] Servicio FREE está READY: `docker exec oracle-26ai-free lsnrctl services`
- [ ] Servicio FREEPDB1 está READY: verificar en services
- [ ] Puerto 1521 es accesible: `Test-NetConnection localhost -Port 1521`
- [ ] SQL*Plus puede conectarse: `sqlplus system/OraclePassword123@//localhost:1521/FREE`

## 🎯 Comandos Rápidos de Diagnóstico

```powershell
# Script completo de diagnóstico
Write-Host "`n=== DIAGNÓSTICO DE CONECTIVIDAD ===" -ForegroundColor Cyan

Write-Host "`n1. Estado del contenedor:" -ForegroundColor Yellow
docker ps --filter name=oracle-26ai-free

Write-Host "`n2. Puertos expuestos:" -ForegroundColor Yellow
docker port oracle-26ai-free

Write-Host "`n3. Estado del listener:" -ForegroundColor Yellow
docker exec oracle-26ai-free lsnrctl status

Write-Host "`n4. Servicios registrados:" -ForegroundColor Yellow
docker exec oracle-26ai-free lsnrctl services

Write-Host "`n5. Test de puerto:" -ForegroundColor Yellow
Test-NetConnection -ComputerName localhost -Port 1521

Write-Host "`n=== FIN DEL DIAGNÓSTICO ===" -ForegroundColor Cyan
```

## 🔗 Referencias

- [Documentación Oracle Listener](https://docs.oracle.com/en/database/oracle/oracle-database/23/netag/)
- [Troubleshooting Oracle Net](https://docs.oracle.com/en/database/oracle/oracle-database/23/netrf/)
- [Docker Networking](https://docs.docker.com/network/)

---

## 💡 Notas Importantes

1. **El script `00_configure_listener.sh` se ejecuta automáticamente** en cada inicio del contenedor.

2. **Si modificas manualmente listener.ora**, los cambios se perderán al reiniciar porque el script lo sobrescribe.

3. **Para cambios permanentes**, edita el archivo:
   ```
   scripts/startup/00_configure_listener.sh
   ```

4. **El listener puede tardar 30-60 segundos** en estar completamente listo después del inicio del contenedor.

5. **Si usas Docker Desktop en Windows**, asegúrate de que:
   - WSL 2 está actualizado
   - Docker Desktop tiene permisos de red
   - No hay VPN interfiriendo con localhost
