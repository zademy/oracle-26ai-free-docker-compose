# 🔥 Conexión Remota desde Otro Equipo - Guía Rápida

## ⚠️ Problema
```
ORA-12541: Cannot connect. No listener at host 192.168.50.90 port 1521
```

No puedes conectarte desde otro equipo en la red.

---

## ✅ Solución en 3 Pasos

### Paso 1: Verificar que el Contenedor está Corriendo

```powershell
docker ps
```

**Debe mostrar:** `oracle-26ai-free` con estado `(healthy)`

---

### Paso 2: Configurar Firewall de Windows

**⚠️ IMPORTANTE: Ejecutar PowerShell como Administrador**

```powershell
# Navegar a la carpeta del proyecto
cd C:\Users\Deep\Documents\workspace\oracle-26

# Ejecutar script de configuración
.\configure-firewall.ps1
```

El script hará:
- ✅ Crear regla de firewall automáticamente
- ✅ Verificar la configuración
- ✅ Mostrar tus direcciones IP
- ✅ Probar la conectividad local

**Resultado esperado:**
```
✓ Firewall rule created successfully!
✓ Local connection successful (localhost:1521)

Local IP Addresses:
  Ethernet: 192.168.50.90
```

---

### Paso 3: Conectar desde el Otro Equipo

#### Opción A: SQL*Plus

```bash
sqlplus devuser/DevPassword123@//192.168.50.90:1521/FREEPDB1
```

#### Opción B: SQL Developer

1. **Connection Name:** Oracle Remote
2. **Username:** `devuser`
3. **Password:** `DevPassword123`
4. **Hostname:** `192.168.50.90` (tu IP del servidor)
5. **Port:** `1521`
6. **Service name:** `FREEPDB1`

#### Opción C: JDBC (Java)

```java
String url = "jdbc:oracle:thin:@//192.168.50.90:1521/FREEPDB1";
String user = "devuser";
String password = "DevPassword123";

Connection conn = DriverManager.getConnection(url, user, password);
```

#### Opción D: Python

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

## 🔍 Verificación y Troubleshooting

### Verificar Firewall (en el servidor)

```powershell
# Ver regla de firewall
Get-NetFirewallRule -DisplayName "Oracle Database 1521"

# Ver detalles del puerto
Get-NetFirewallRule -DisplayName "Oracle Database 1521" | Get-NetFirewallPortFilter
```

**Debe mostrar:**
- Protocol: TCP
- LocalPort: 1521
- Enabled: True

### Probar Conectividad (desde el otro equipo)

```powershell
# Test de puerto
Test-NetConnection -ComputerName 192.168.50.90 -Port 1521
```

**Debe mostrar:**
```
TcpTestSucceeded : True
```

### Si aún no funciona:

1. **Verificar que no hay otro firewall:**
   - Antivirus con firewall propio
   - Firewall de red corporativa
   - VPN activa

2. **Verificar que las IPs son correctas:**
   ```powershell
   # En el servidor
   ipconfig
   
   # En el cliente
   ping 192.168.50.90
   ```

3. **Verificar listener:**
   ```powershell
   docker exec oracle-26ai-free lsnrctl status
   ```
   
   Debe mostrar: `(HOST=0.0.0.0)(PORT=1521)`

4. **Ver logs detallados:**
   ```powershell
   docker logs oracle-26ai-free | Select-String "Listener"
   ```

---

## 📋 Checklist de Diagnóstico

- [ ] Contenedor está corriendo (`docker ps`)
- [ ] Estado es `healthy`
- [ ] Listener escucha en 0.0.0.0 (`lsnrctl status`)
- [ ] Puerto 1521 expuesto (`docker port oracle-26ai-free`)
- [ ] Regla de firewall creada (`Get-NetFirewallRule`)
- [ ] Conexión local funciona (`Test-NetConnection localhost -Port 1521`)
- [ ] Conexión por IP funciona (`Test-NetConnection <IP> -Port 1521`)
- [ ] IP del servidor es correcta (`ipconfig`)
- [ ] Cliente puede hacer ping al servidor (`ping <IP>`)

---

## 🎯 Usuarios Disponibles para Conexión Remota

### Usuario de Desarrollo (RECOMENDADO)
```
Usuario: devuser
Password: DevPassword123
Service: FREEPDB1
String: devuser/DevPassword123@//192.168.50.90:1521/FREEPDB1
```

### Usuario SYSTEM
```
Usuario: system
Password: OraclePassword123
Service: FREE
String: system/OraclePassword123@//192.168.50.90:1521/FREE
```

### Usuario PDBADMIN
```
Usuario: pdbadmin
Password: OraclePassword123
Service: FREEPDB1
String: pdbadmin/OraclePassword123@//192.168.50.90:1521/FREEPDB1
```

---

## 🔐 Seguridad

**⚠️ Para producción:**

1. **Cambiar todas las contraseñas**
2. **Configurar firewall con reglas más restrictivas:**
   ```powershell
   # Permitir solo desde IPs específicas
   New-NetFirewallRule -DisplayName "Oracle Database 1521" `
       -Direction Inbound `
       -Protocol TCP `
       -LocalPort 1521 `
       -Action Allow `
       -RemoteAddress 192.168.50.0/24  # Solo tu red
   ```

3. **Usar SSL/TLS para conexiones**
4. **Considerar usar VPN**

---

## 📚 Documentación Completa

- [LISTENER_TROUBLESHOOTING.md](LISTENER_TROUBLESHOOTING.md) - Troubleshooting completo
- [CONNECTION_EXAMPLES.md](CONNECTION_EXAMPLES.md) - Más ejemplos de conexión
- [DEVUSER_GUIDE.md](DEVUSER_GUIDE.md) - Guía del usuario de desarrollo

---

## 💡 Tips

### Obtener tu IP rápidamente:
```powershell
(Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike "*Loopback*"}).IPAddress
```

### Test rápido desde el cliente:
```powershell
telnet 192.168.50.90 1521
```

Si ves una pantalla en blanco o caracteres raros, ¡el puerto está abierto! ✅

---

**¿Necesitas ayuda?** Consulta [LISTENER_TROUBLESHOOTING.md](LISTENER_TROUBLESHOOTING.md) para diagnóstico detallado.
