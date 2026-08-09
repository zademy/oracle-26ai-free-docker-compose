# Remote Connection from Another Machine - Quick Guide

## Problem
```
ORA-12541: Cannot connect. No listener at host 192.168.50.90 port 1521
```

You cannot connect from another machine on the network.

---

## Solution in 3 Steps

### Step 1: Verify the Container is Running

```powershell
docker ps
```

**Should show:** `oracle-26ai-free` with status `(healthy)`

---

### Step 2: Configure Windows Firewall

**IMPORTANT: Run PowerShell as Administrator**

```powershell
# Navigate to the project folder
cd C:\Users\Deep\Documents\workspace\oracle-26ai-free

# Run the configuration script
.\configure-firewall.ps1
```

The script will:
- Create the firewall rule automatically
- Verify the configuration
- Show your IP addresses
- Test local connectivity

**Expected result:**
```
- Firewall rule created successfully!
- Local connection successful (localhost:1521)

Local IP Addresses:
  Ethernet: 192.168.50.90
```

---

### Step 3: Connect from the Other Machine

#### Option A: SQL*Plus

```bash
sqlplus devuser/DevPassword123@//192.168.50.90:1521/FREEPDB1
```

#### Option B: SQL Developer

1. **Connection Name:** Oracle Remote
2. **Username:** `devuser`
3. **Password:** `DevPassword123`
4. **Hostname:** `192.168.50.90` (your server IP)
5. **Port:** `1521`
6. **Service name:** `FREEPDB1`

#### Option C: JDBC (Java)

```java
String url = "jdbc:oracle:thin:@//192.168.50.90:1521/FREEPDB1";
String user = "devuser";
String password = "DevPassword123";

Connection conn = DriverManager.getConnection(url, user, password);
```

#### Option D: Python

```python
import oracledb

connection = oracledb.connect(
    user='devuser',
    password='DevPassword123',
    host='192.168.50.90',
    port=1521,
    service_name='FREEPDB1'
)
```

---

## Verification and Troubleshooting

### Verify Firewall (on the server)

```powershell
# View firewall rule
Get-NetFirewallRule -DisplayName "Oracle Database 1521"

# View port details
Get-NetFirewallRule -DisplayName "Oracle Database 1521" | Get-NetFirewallPortFilter
```

**Should show:**
- Protocol: TCP
- LocalPort: 1521
- Enabled: True

### Test Connectivity (from the other machine)

```powershell
# Port test
Test-NetConnection -ComputerName 192.168.50.90 -Port 1521
```

**Should show:**
```
TcpTestSucceeded : True
```

### If it still does not work:

1. **Verify there is no other firewall:**
   - Antivirus with its own firewall
   - Corporate network firewall
   - Active VPN

2. **Verify the IPs are correct:**
   ```powershell
   # On the server
   ipconfig
   
   # On the client
   ping 192.168.50.90
   ```

3. **Verify listener:**
   ```powershell
   docker exec oracle-26ai-free lsnrctl status
   ```
   
   Should show: `(HOST=0.0.0.0)(PORT=1521)`

4. **View detailed logs:**
   ```powershell
   docker logs oracle-26ai-free | Select-String "Listener"
   ```

---

## Diagnostic Checklist

- [ ] Container is running (`docker ps`)
- [ ] Status is `healthy`
- [ ] Listener is listening on 0.0.0.0 (`lsnrctl status`)
- [ ] Port 1521 is exposed (`docker port oracle-26ai-free`)
- [ ] Firewall rule is created (`Get-NetFirewallRule`)
- [ ] Local connection works (`Test-NetConnection localhost -Port 1521`)
- [ ] IP connection works (`Test-NetConnection <IP> -Port 1521`)
- [ ] Server IP is correct (`ipconfig`)
- [ ] Client can ping the server (`ping <IP>`)

---

## Available Users for Remote Connection

### Development User (RECOMMENDED)
```
Username: devuser
Password: DevPassword123
Service: FREEPDB1
String: devuser/DevPassword123@//192.168.50.90:1521/FREEPDB1
```

### SYSTEM User
```
Username: system
Password: OraclePassword123
Service: FREE
String: system/OraclePassword123@//192.168.50.90:1521/FREE
```

### PDBADMIN User
```
Username: pdbadmin
Password: OraclePassword123
Service: FREEPDB1
String: pdbadmin/OraclePassword123@//192.168.50.90:1521/FREEPDB1
```

---

## Security

**For production:**

1. **Change all passwords**
2. **Configure firewall with more restrictive rules:**
   ```powershell
   # Allow only from specific IPs
   New-NetFirewallRule -DisplayName "Oracle Database 1521" `
       -Direction Inbound `
       -Protocol TCP `
       -LocalPort 1521 `
       -Action Allow `
       -RemoteAddress 192.168.50.0/24  # Only your network
   ```

3. **Use SSL/TLS for connections**
4. **Consider using VPN**

---

## Full Documentation

- [LISTENER_TROUBLESHOOTING.md](LISTENER_TROUBLESHOOTING.md) - Complete troubleshooting
- [CONNECTION_EXAMPLES.md](CONNECTION_EXAMPLES.md) - More connection examples
- [DEVUSER_GUIDE.md](DEVUSER_GUIDE.md) - Development user guide

---

## Tips

### Get your IP quickly:
```powershell
(Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike "*Loopback*"}).IPAddress
```

### Quick test from the client:
```powershell
telnet 192.168.50.90 1521
```

If you see a blank screen or strange characters, the port is open.

---

**Need help?** See [LISTENER_TROUBLESHOOTING.md](LISTENER_TROUBLESHOOTING.md) for detailed diagnosis.
