# Gestión de Volúmenes Docker para Oracle Database

Este documento explica cómo gestionar los volúmenes Docker utilizados por Oracle Database 26ai Free.

## Volúmenes Administrados por Docker

Los datos de la base de datos se almacenan en un volumen administrado por Docker llamado `oracle-data`. Esto tiene varias ventajas:

✅ **Mejor rendimiento** - Docker optimiza el almacenamiento según el sistema operativo  
✅ **Portable** - Los volúmenes pueden moverse entre hosts fácilmente  
✅ **Seguro** - Docker gestiona permisos automáticamente  
✅ **No contamina** - No crea directorios en tu proyecto  

---

## Comandos Básicos de Gestión

### Ver todos los volúmenes

```powershell
docker volume ls
```

### Inspeccionar el volumen de Oracle

```powershell
docker volume inspect oracle-26_oracle-data
```

Esto mostrará información detallada como:
- Ubicación física en el sistema
- Driver utilizado
- Fecha de creación
- Tamaño

### Ver el tamaño del volumen

```powershell
docker system df -v
```

---

## Backup y Restauración

### Crear un Backup

```powershell
# Crear directorio para backups si no existe
mkdir backups -Force

# Crear backup del volumen (con timestamp)
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
docker run --rm `
  -v oracle-26_oracle-data:/data `
  -v ${PWD}/backups:/backup `
  ubuntu tar czf /backup/oracle-backup-$timestamp.tar.gz -C /data .
```

### Restaurar desde Backup

```powershell
# Detener el contenedor primero
docker-compose down

# Restaurar desde el backup más reciente
$latestBackup = Get-ChildItem .\backups\oracle-backup-*.tar.gz | Sort-Object LastWriteTime -Descending | Select-Object -First 1

docker run --rm `
  -v oracle-26_oracle-data:/data `
  -v ${PWD}/backups:/backup `
  ubuntu tar xzf /backup/$($latestBackup.Name) -C /data

# Reiniciar el contenedor
docker-compose up -d
```

### Script de Backup Automatizado

```powershell
# backup-oracle.ps1
$backupDir = ".\backups"
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = "oracle-backup-$timestamp.tar.gz"

Write-Host "Creating backup: $backupFile" -ForegroundColor Green

docker run --rm `
  -v oracle-26_oracle-data:/data `
  -v ${PWD}/backups:/backup `
  ubuntu tar czf /backup/$backupFile -C /data .

if ($LASTEXITCODE -eq 0) {
    Write-Host "Backup created successfully!" -ForegroundColor Green
    
    # Opcional: Eliminar backups antiguos (más de 7 días)
    Get-ChildItem $backupDir -Filter "oracle-backup-*.tar.gz" | 
        Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | 
        Remove-Item -Force
    
    Write-Host "Old backups cleaned up" -ForegroundColor Yellow
} else {
    Write-Host "Backup failed!" -ForegroundColor Red
}
```

---

## Migración de Datos

### Copiar volumen a otro servidor

**En el servidor origen:**

```powershell
# Crear backup
docker run --rm `
  -v oracle-26_oracle-data:/data `
  -v ${PWD}:/backup `
  ubuntu tar czf /backup/oracle-migration.tar.gz -C /data .

# Transferir oracle-migration.tar.gz al servidor destino
```

**En el servidor destino:**

```powershell
# Crear el volumen
docker volume create oracle-26_oracle-data

# Restaurar los datos
docker run --rm `
  -v oracle-26_oracle-data:/data `
  -v ${PWD}:/backup `
  ubuntu tar xzf /backup/oracle-migration.tar.gz -C /data

# Iniciar el contenedor
docker-compose up -d
```

---

## Exportar/Importar Datos Lógicos

### Exportar esquemas usando Data Pump

```powershell
# Crear directorio para dumps
docker exec oracle-26ai-free mkdir -p /opt/oracle/admin/FREE/dpdump

# Exportar esquema
docker exec oracle-26ai-free expdp system/OraclePassword123@FREEPDB1 \
  DIRECTORY=DATA_PUMP_DIR \
  DUMPFILE=export_$(Get-Date -Format "yyyyMMdd").dmp \
  LOGFILE=export_$(Get-Date -Format "yyyyMMdd").log \
  SCHEMAS=APPUSER
```

### Copiar dump al host

```powershell
docker cp oracle-26ai-free:/opt/oracle/admin/FREE/dpdump/export_20251019.dmp ./backups/
```

---

## Limpiar Volúmenes

### Eliminar el volumen de Oracle (⚠️ DESTRUCTIVO)

```powershell
# Detener y eliminar el contenedor
docker-compose down

# Eliminar el volumen
docker volume rm oracle-26_oracle-data
```

### Eliminar todos los volúmenes no utilizados

```powershell
# Ver volúmenes huérfanos
docker volume ls -f dangling=true

# Eliminar volúmenes no utilizados
docker volume prune
```

---

## Monitoreo de Espacio

### Ver cuánto espacio usa Docker

```powershell
docker system df
```

### Ver detalles de cada volumen

```powershell
docker system df -v
```

### Liberar espacio (sin afectar volúmenes en uso)

```powershell
# Limpiar build cache, contenedores detenidos, redes e imágenes sin usar
docker system prune -a

# Limpiar solo volúmenes no utilizados
docker volume prune
```

---

## Ubicación Física de los Volúmenes

### Windows con Docker Desktop

Los volúmenes se almacenan dentro de la VM de Docker Desktop:

```powershell
# Ver ubicación
docker volume inspect oracle-26_oracle-data --format '{{.Mountpoint}}'
```

Para acceder a los archivos (avanzado):

```powershell
# Acceder a la VM de Docker Desktop
docker run -it --rm --privileged --pid=host alpine nsenter -t 1 -m -u -n -i sh

# Dentro de la VM, navegar a:
cd /var/lib/docker/volumes/oracle-26_oracle-data/_data
```

---

## Troubleshooting

### El volumen no se elimina

```powershell
# Ver qué contenedores lo están usando
docker ps -a --filter volume=oracle-26_oracle-data

# Eliminar contenedores que lo usan
docker rm -f <container_id>

# Intentar eliminar el volumen nuevamente
docker volume rm oracle-26_oracle-data
```

### Permiso denegado al restaurar

```powershell
# Usar el usuario correcto (oracle = uid:54321)
docker run --rm -u 54321:54321 `
  -v oracle-26_oracle-data:/data `
  -v ${PWD}/backups:/backup `
  ubuntu tar xzf /backup/oracle-backup.tar.gz -C /data
```

### Volumen lleno

```powershell
# Verificar espacio disponible
docker exec oracle-26ai-free df -h /opt/oracle/oradata

# Limpiar archive logs dentro del contenedor
docker exec -it oracle-26ai-free sqlplus / as sysdba
# SQL> @?/rdbms/admin/catnoarc.sql
```

---

## Mejores Prácticas

1. **Backups Regulares**: Automatiza backups diarios o semanales
2. **Retención**: Mantén al menos 3-7 días de backups
3. **Monitoreo**: Revisa el espacio usado regularmente
4. **Testing**: Prueba tus restauraciones periódicamente
5. **Documentación**: Documenta tu estrategia de backup

---

## Scripts de Utilidad

### Script de Backup Completo

Crear archivo `backup-oracle.ps1`:

```powershell
param(
    [string]$BackupDir = ".\backups",
    [int]$RetentionDays = 7
)

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = "oracle-backup-$timestamp.tar.gz"
$volumeName = "oracle-26_oracle-data"

# Crear directorio de backups
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

Write-Host "Starting backup of $volumeName..." -ForegroundColor Cyan

# Crear backup
docker run --rm `
  -v ${volumeName}:/data `
  -v ${PWD}/${BackupDir}:/backup `
  ubuntu tar czf /backup/$backupFile -C /data .

if ($LASTEXITCODE -eq 0) {
    $backupPath = Join-Path $BackupDir $backupFile
    $size = (Get-Item $backupPath).Length / 1MB
    
    Write-Host "✓ Backup created successfully!" -ForegroundColor Green
    Write-Host "  File: $backupFile" -ForegroundColor White
    Write-Host "  Size: $([math]::Round($size, 2)) MB" -ForegroundColor White
    
    # Limpiar backups antiguos
    $oldBackups = Get-ChildItem $BackupDir -Filter "oracle-backup-*.tar.gz" | 
        Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$RetentionDays) }
    
    if ($oldBackups) {
        Write-Host "`nCleaning up old backups (older than $RetentionDays days)..." -ForegroundColor Yellow
        $oldBackups | ForEach-Object {
            Write-Host "  Removing: $($_.Name)" -ForegroundColor Gray
            Remove-Item $_.FullName -Force
        }
    }
} else {
    Write-Host "✗ Backup failed!" -ForegroundColor Red
    exit 1
}
```

Uso:

```powershell
# Backup con configuración por defecto
.\backup-oracle.ps1

# Backup personalizado
.\backup-oracle.ps1 -BackupDir "D:\Backups\Oracle" -RetentionDays 30
```

---

## Referencias

- [Docker Volumes Documentation](https://docs.docker.com/storage/volumes/)
- [Oracle Database Backup Strategies](https://docs.oracle.com/en/database/oracle/oracle-database/)
