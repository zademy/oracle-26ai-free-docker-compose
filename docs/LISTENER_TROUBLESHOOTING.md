# Listener and Connectivity Verification

This document helps you verify that the Oracle Listener is configured correctly and that you can connect remotely.

## Verify Listener Status

### From PowerShell (outside the container)

```powershell
# Check listener status
docker exec oracle-26ai-free lsnrctl status

# Check registered services
docker exec oracle-26ai-free lsnrctl services

# Check configuration script logs
docker logs oracle-26ai-free | Select-String "Listener"
```

### From inside the container

```powershell
# Enter the container
docker exec -it oracle-26ai-free bash

# Verify listener
lsnrctl status
lsnrctl services

# View listener configuration
cat /opt/oracle/product/23ai/dbhomeFree/network/admin/listener.ora

# View tnsnames configuration
cat /opt/oracle/product/23ai/dbhomeFree/network/admin/tnsnames.ora
```

## Expected Output

When the listener is correctly configured, you should see:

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

**Key points to verify:**
- `HOST=0.0.0.0` (not localhost or 127.0.0.1)
- `PORT=1521`
- Service "FREE" status READY
- Service "FREEPDB1" status READY

## Test Connectivity

### 1. From the host with SQL*Plus

```powershell
# Test connection to the CDB
sqlplus system/OraclePassword123@//localhost:1521/FREE

# Test connection to the PDB
sqlplus pdbadmin/OraclePassword123@//localhost:1521/FREEPDB1
```

### 2. From the host with telnet

```powershell
# Verify the port is open
Test-NetConnection -ComputerName localhost -Port 1521
```

**Expected output:**
```
ComputerName     : localhost
RemoteAddress    : ::1
RemotePort       : 1521
InterfaceAlias   : Loopback Pseudo-Interface 1
SourceAddress    : ::1
TcpTestSucceeded : True
```

### 3. From the host with PowerShell

```powershell
# TCP connection test
$connection = New-Object System.Net.Sockets.TcpClient("localhost", 1521)
if ($connection.Connected) {
    Write-Host "Port 1521 is reachable" -ForegroundColor Green
    $connection.Close()
} else {
    Write-Host "Port 1521 is NOT reachable" -ForegroundColor Red
}
```

## Troubleshooting

### Problem: "ORA-12541: Cannot connect" from another machine on the network

**Symptom:** You cannot connect from another machine using the server's IP (e.g. 192.168.50.90)

**Cause:** Windows Firewall blocking inbound connections on port 1521

**Quick fix:**

1. **Run the firewall configuration script** (as Administrator):
   ```powershell
   .\configure-firewall.ps1
   ```

2. **Verify the rule was created:**
   ```powershell
   Get-NetFirewallRule -DisplayName "Oracle Database 1521"
   ```

3. **Test from the other machine:**
   ```bash
   # Test TCP connectivity
   telnet 192.168.50.90 1521
   
   # Or with PowerShell
   Test-NetConnection -ComputerName 192.168.50.90 -Port 1521
   
   # Connect with SQL*Plus
   sqlplus devuser/DevPassword123@//192.168.50.90:1521/FREEPDB1
   ```

**Step-by-step diagnosis:**

```powershell
# 1. Verify Docker exposes the port
docker port oracle-26ai-free
# Should show: 1521/tcp -> 0.0.0.0:1521

# 2. Verify the listener is bound to 0.0.0.0
docker exec oracle-26ai-free lsnrctl status
# Should show: (HOST=0.0.0.0)(PORT=1521)

# 3. Get your local IP
ipconfig | Select-String "IPv4"

# 4. Test local connection
Test-NetConnection -ComputerName localhost -Port 1521

# 5. Test connection by IP
Test-NetConnection -ComputerName <YOUR_IP> -Port 1521

# 6. If step 5 fails, configure the firewall
.\configure-firewall.ps1
```

### Problem: "No listener" or "Connection refused"

**Cause:** The listener is not running or is not configured correctly.

**Fix 1:** Restart the container
```powershell
docker-compose restart
```

**Fix 2:** Check the logs
```powershell
docker logs oracle-26ai-free
```

**Fix 3:** Manually run the configuration script
```powershell
docker exec oracle-26ai-free /bin/bash /opt/oracle/scripts/startup/00_configure_listener.sh
```

### Problem: "ORA-12514: TNS:listener does not currently know of service"

**Cause:** The service is not registered with the listener.

**Fix 1:** Check the services
```powershell
docker exec oracle-26ai-free lsnrctl services
```

**Fix 2:** Wait a few minutes
Registration may take 1-2 minutes after startup.

**Fix 3:** Force registration
```powershell
docker exec -it oracle-26ai-free sqlplus / as sysdba
SQL> ALTER SYSTEM REGISTER;
SQL> EXIT;

# Verify again
docker exec oracle-26ai-free lsnrctl services
```

### Problem: The listener is bound to localhost instead of 0.0.0.0

**Cause:** The listener.ora file was not applied correctly.

**Fix:** Reconfigure manually
```powershell
# Run the configuration script
docker exec oracle-26ai-free /bin/bash /opt/oracle/scripts/startup/00_configure_listener.sh

# Restart the listener
docker exec oracle-26ai-free lsnrctl stop
docker exec oracle-26ai-free lsnrctl start
```

### Problem: Firewall blocking port 1521

**Cause:** Windows Firewall blocks inbound connections from other machines.

**Symptom:** `ORA-12541: Cannot connect. No listener at host` from another machine on the network.

**Fix 1: Run the firewall configuration script (RECOMMENDED)**

```powershell
# Run as Administrator
.\configure-firewall.ps1
```

This script:
- Creates the firewall rule automatically
- Verifies the configuration
- Shows your IP addresses
- Tests connectivity

**Fix 2: Manual firewall configuration**

```powershell
# Run as Administrator
New-NetFirewallRule -DisplayName "Oracle Database 1521" `
    -Direction Inbound `
    -Protocol TCP `
    -LocalPort 1521 `
    -Action Allow `
    -Profile Any
```

**Fix 3: Use the Windows Firewall GUI**

1. Open "Windows Defender Firewall with Advanced Security"
2. Click "Inbound Rules" -> "New Rule"
3. Select "Port" -> Next
4. TCP, Specific local ports: `1521` -> Next
5. Allow the connection -> Next
6. Apply to: Domain, Private, Public -> Next
7. Name: `Oracle Database 1521` -> Finish

**Verify the created rule:**

```powershell
Get-NetFirewallRule -DisplayName "Oracle Database 1521" | Get-NetFirewallPortFilter
```

## Verification Checklist

Use this checklist to verify that everything is working:

- [ ] Container is running: `docker ps`
- [ ] State is `healthy`: `docker ps` shows `(healthy)`
- [ ] Port 1521 is mapped: `docker port oracle-26ai-free`
- [ ] Listener is running: `docker exec oracle-26ai-free lsnrctl status`
- [ ] Listener bound to 0.0.0.0: check `Listening Endpoints`
- [ ] Service FREE is READY: `docker exec oracle-26ai-free lsnrctl services`
- [ ] Service FREEPDB1 is READY: check in services
- [ ] Port 1521 is reachable: `Test-NetConnection localhost -Port 1521`
- [ ] SQL*Plus can connect: `sqlplus system/OraclePassword123@//localhost:1521/FREE`

## Quick Diagnostic Commands

```powershell
# Full diagnostic script
Write-Host "`n=== CONNECTIVITY DIAGNOSTICS ===" -ForegroundColor Cyan

Write-Host "`n1. Container status:" -ForegroundColor Yellow
docker ps --filter name=oracle-26ai-free

Write-Host "`n2. Exposed ports:" -ForegroundColor Yellow
docker port oracle-26ai-free

Write-Host "`n3. Listener status:" -ForegroundColor Yellow
docker exec oracle-26ai-free lsnrctl status

Write-Host "`n4. Registered services:" -ForegroundColor Yellow
docker exec oracle-26ai-free lsnrctl services

Write-Host "`n5. Port test:" -ForegroundColor Yellow
Test-NetConnection -ComputerName localhost -Port 1521

Write-Host "`n=== END OF DIAGNOSTICS ===" -ForegroundColor Cyan
```

## References

- [Oracle Listener Documentation](https://docs.oracle.com/en/database/oracle/oracle-database/23/netag/)
- [Troubleshooting Oracle Net](https://docs.oracle.com/en/database/oracle/oracle-database/23/netrf/)
- [Docker Networking](https://docs.docker.com/network/)

---

## Important Notes

1. **The `00_configure_listener.sh` script runs automatically** on every container start.

2. **If you manually modify listener.ora**, the changes will be lost on restart because the script overwrites it.

3. **For permanent changes**, edit the file:
   ```
   scripts/startup/00_configure_listener.sh
   ```

4. **The listener may take 30-60 seconds** to be fully ready after the container starts.

5. **If you use Docker Desktop on Windows**, make sure that:
   - WSL 2 is up to date
   - Docker Desktop has network permissions
   - No VPN is interfering with localhost
