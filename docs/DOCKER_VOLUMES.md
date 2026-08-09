# Docker Volume Management for Oracle Database

This document explains how to manage the Docker volumes used by Oracle Database 26ai Free.

## Docker-Managed Volumes

The database data is stored in a Docker-managed volume named `oracle-data`. This has several advantages:

- **Better performance** - Docker optimizes storage based on the operating system
- **Portable** - Volumes can be moved between hosts easily
- **Secure** - Docker manages permissions automatically
- **Non-polluting** - Does not create directories in your project

---

## Basic Management Commands

### View all volumes

```powershell
docker volume ls
```

### Inspect the Oracle volume

```powershell
docker volume inspect oracle-26ai-free_oracle-data
```

This will show detailed information such as:
- Physical location on the system
- Driver used
- Creation date
- Size

### View the volume size

```powershell
docker system df -v
```

---

## Backup and Restore

### Create a Backup

```powershell
# Create backups directory if it does not exist
mkdir backups -Force

# Create a volume backup (with timestamp)
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
docker run --rm `
  -v oracle-26ai-free_oracle-data:/data `
  -v ${PWD}/backups:/backup `
  ubuntu tar czf /backup/oracle-backup-$timestamp.tar.gz -C /data .
```

### Restore from Backup

```powershell
# Stop the container first
docker-compose down

# Restore from the most recent backup
$latestBackup = Get-ChildItem .\backups\oracle-backup-*.tar.gz | Sort-Object LastWriteTime -Descending | Select-Object -First 1

docker run --rm `
  -v oracle-26ai-free_oracle-data:/data `
  -v ${PWD}/backups:/backup `
  ubuntu tar xzf /backup/$($latestBackup.Name) -C /data

# Restart the container
docker-compose up -d
```

### Automated Backup Script

```powershell
# backup-oracle.ps1
$backupDir = ".\backups"
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = "oracle-backup-$timestamp.tar.gz"

Write-Host "Creating backup: $backupFile" -ForegroundColor Green

docker run --rm `
  -v oracle-26ai-free_oracle-data:/data `
  -v ${PWD}/backups:/backup `
  ubuntu tar czf /backup/$backupFile -C /data .

if ($LASTEXITCODE -eq 0) {
    Write-Host "Backup created successfully!" -ForegroundColor Green
    
    # Optional: Remove old backups (older than 7 days)
    Get-ChildItem $backupDir -Filter "oracle-backup-*.tar.gz" | 
        Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | 
        Remove-Item -Force
    
    Write-Host "Old backups cleaned up" -ForegroundColor Yellow
} else {
    Write-Host "Backup failed!" -ForegroundColor Red
}
```

---

## Data Migration

### Copy volume to another server

**On the source server:**

```powershell
# Create backup
docker run --rm `
  -v oracle-26ai-free_oracle-data:/data `
  -v ${PWD}:/backup `
  ubuntu tar czf /backup/oracle-migration.tar.gz -C /data .

# Transfer oracle-migration.tar.gz to the destination server
```

**On the destination server:**

```powershell
# Create the volume
docker volume create oracle-26ai-free_oracle-data

# Restore the data
docker run --rm `
  -v oracle-26ai-free_oracle-data:/data `
  -v ${PWD}:/backup `
  ubuntu tar xzf /backup/oracle-migration.tar.gz -C /data

# Start the container
docker-compose up -d
```

---

## Export/Import Logical Data

### Export schemas using Data Pump

```powershell
# Create directory for dumps
docker exec oracle-26ai-free mkdir -p /opt/oracle/admin/FREE/dpdump

# Export schema
docker exec oracle-26ai-free expdp system/OraclePassword123@FREEPDB1 \
  DIRECTORY=DATA_PUMP_DIR \
  DUMPFILE=export_$(Get-Date -Format "yyyyMMdd").dmp \
  LOGFILE=export_$(Get-Date -Format "yyyyMMdd").log \
  SCHEMAS=APPUSER
```

### Copy dump to host

```powershell
docker cp oracle-26ai-free:/opt/oracle/admin/FREE/dpdump/export_20251019.dmp ./backups/
```

---

## Clean Volumes

### Remove the Oracle volume (DESTRUCTIVE)

```powershell
# Stop and remove the container
docker-compose down

# Remove the volume
docker volume rm oracle-26ai-free_oracle-data
```

### Remove all unused volumes

```powershell
# View orphaned volumes
docker volume ls -f dangling=true

# Remove unused volumes
docker volume prune
```

---

## Space Monitoring

### View how much space Docker uses

```powershell
docker system df
```

### View details of each volume

```powershell
docker system df -v
```

### Free up space (without affecting in-use volumes)

```powershell
# Clean build cache, stopped containers, networks, and unused images
docker system prune -a

# Clean only unused volumes
docker volume prune
```

---

## Physical Location of Volumes

### Windows with Docker Desktop

Volumes are stored inside the Docker Desktop VM:

```powershell
# View location
docker volume inspect oracle-26ai-free_oracle-data --format '{{.Mountpoint}}'
```

To access the files (advanced):

```powershell
# Access the Docker Desktop VM
docker run -it --rm --privileged --pid=host alpine nsenter -t 1 -m -u -n -i sh

# Inside the VM, navigate to:
cd /var/lib/docker/volumes/oracle-26ai-free_oracle-data/_data
```

---

## Troubleshooting

### The volume cannot be removed

```powershell
# View which containers are using it
docker ps -a --filter volume=oracle-26ai-free_oracle-data

# Remove containers that use it
docker rm -f <container_id>

# Try to remove the volume again
docker volume rm oracle-26ai-free_oracle-data
```

### Permission denied on restore

```powershell
# Use the correct user (oracle = uid:54321)
docker run --rm -u 54321:54321 `
  -v oracle-26ai-free_oracle-data:/data `
  -v ${PWD}/backups:/backup `
  ubuntu tar xzf /backup/oracle-backup.tar.gz -C /data
```

### Volume full

```powershell
# Verify available space
docker exec oracle-26ai-free df -h /opt/oracle/oradata

# Clean archive logs inside the container
docker exec -it oracle-26ai-free sqlplus / as sysdba
# SQL> @?/rdbms/admin/catnoarc.sql
```

---

## Best Practices

1. **Regular Backups**: Automate daily or weekly backups
2. **Retention**: Keep at least 3-7 days of backups
3. **Monitoring**: Regularly review used space
4. **Testing**: Test your restores periodically
5. **Documentation**: Document your backup strategy

---

## Utility Scripts

### Full Backup Script

Create file `backup-oracle.ps1`:

```powershell
param(
    [string]$BackupDir = ".\backups",
    [int]$RetentionDays = 7
)

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = "oracle-backup-$timestamp.tar.gz"
$volumeName = "oracle-26ai-free_oracle-data"

# Create backups directory
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

Write-Host "Starting backup of $volumeName..." -ForegroundColor Cyan

# Create backup
docker run --rm `
  -v ${volumeName}:/data `
  -v ${PWD}/${BackupDir}:/backup `
  ubuntu tar czf /backup/$backupFile -C /data .

if ($LASTEXITCODE -eq 0) {
    $backupPath = Join-Path $BackupDir $backupFile
    $size = (Get-Item $backupPath).Length / 1MB
    
    Write-Host "Backup created successfully!" -ForegroundColor Green
    Write-Host "  File: $backupFile" -ForegroundColor White
    Write-Host "  Size: $([math]::Round($size, 2)) MB" -ForegroundColor White
    
    # Clean old backups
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
    Write-Host "Backup failed!" -ForegroundColor Red
    exit 1
}
```

Usage:

```powershell
# Backup with default configuration
.\backup-oracle.ps1

# Custom backup
.\backup-oracle.ps1 -BackupDir "D:\Backups\Oracle" -RetentionDays 30
```

---

## References

- [Docker Volumes Documentation](https://docs.docker.com/storage/volumes/)
- [Oracle Database Backup Strategies](https://docs.oracle.com/en/database/oracle/oracle-database/)
