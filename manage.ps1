# Oracle Database 26ai Free - Management Script
# This script provides common operations for managing the Oracle database container

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('start', 'stop', 'restart', 'status', 'logs', 'connect', 'password', 'clean', 'help')]
    [string]$Action = 'help'
)

$ContainerName = "oracle-26ai-free"
$DefaultPassword = "OraclePassword123"

function Show-Help {
    Write-Host @"

Oracle Database 26ai Free - Management Script
==============================================

Usage: .\manage.ps1 <action>

Available Actions:
  start       - Start the Oracle database container
  stop        - Stop the Oracle database container
  restart     - Restart the Oracle database container
  status      - Show container status and health
  logs        - Show container logs (follow mode)
  connect     - Connect to the database using SQL*Plus (as SYSTEM)
  password    - Change the database password
  clean       - Stop container and remove all data (WARNING: destructive!)
  help        - Show this help message

Examples:
  .\manage.ps1 start
  .\manage.ps1 logs
  .\manage.ps1 connect
  .\manage.ps1 password

"@
}

function Start-Database {
    Write-Host "Starting Oracle Database container..." -ForegroundColor Green
    docker-compose up -d
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "`nDatabase container started successfully!" -ForegroundColor Green
        Write-Host "Use '.\manage.ps1 logs' to monitor startup progress" -ForegroundColor Yellow
        Write-Host "Use '.\manage.ps1 status' to check health status" -ForegroundColor Yellow
    } else {
        Write-Host "Failed to start container" -ForegroundColor Red
    }
}

function Stop-Database {
    Write-Host "Stopping Oracle Database container..." -ForegroundColor Yellow
    docker-compose stop
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Database container stopped successfully!" -ForegroundColor Green
    } else {
        Write-Host "Failed to stop container" -ForegroundColor Red
    }
}

function Restart-Database {
    Write-Host "Restarting Oracle Database container..." -ForegroundColor Yellow
    docker-compose restart
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Database container restarted successfully!" -ForegroundColor Green
    } else {
        Write-Host "Failed to restart container" -ForegroundColor Red
    }
}

function Show-Status {
    Write-Host "Oracle Database Container Status:" -ForegroundColor Cyan
    Write-Host "=================================" -ForegroundColor Cyan
    docker-compose ps
    
    Write-Host "`nContainer Details:" -ForegroundColor Cyan
    docker inspect $ContainerName --format='{{.State.Status}} - Health: {{.State.Health.Status}}' 2>$null
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Container is not running or doesn't exist" -ForegroundColor Red
    }
}

function Show-Logs {
    Write-Host "Showing Oracle Database logs (Ctrl+C to exit)..." -ForegroundColor Cyan
    docker-compose logs -f
}

function Connect-Database {
    Write-Host "Connecting to Oracle Database as SYSTEM user..." -ForegroundColor Green
    Write-Host "Default password: $DefaultPassword" -ForegroundColor Yellow
    Write-Host ""
    
    docker exec -it $ContainerName sqlplus system/$DefaultPassword@FREE
}

function Change-Password {
    Write-Host "Change Oracle Database Password" -ForegroundColor Cyan
    Write-Host "================================" -ForegroundColor Cyan
    Write-Host "This will change the password for SYS, SYSTEM, and PDBADMIN users" -ForegroundColor Yellow
    Write-Host ""
    
    $NewPassword = Read-Host "Enter new password" -AsSecureString
    $PlainPassword = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($NewPassword)
    )
    
    if ($PlainPassword) {
        Write-Host "Changing password..." -ForegroundColor Yellow
        docker exec $ContainerName ./setPassword.sh $PlainPassword
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Password changed successfully!" -ForegroundColor Green
            Write-Host "Don't forget to update the password in docker-compose.yml if you want it to persist" -ForegroundColor Yellow
        } else {
            Write-Host "Failed to change password" -ForegroundColor Red
        }
    } else {
        Write-Host "Password cannot be empty" -ForegroundColor Red
    }
}

function Clean-Database {
    Write-Host "WARNING: This will PERMANENTLY DELETE all database data!" -ForegroundColor Red
    Write-Host "========================================================" -ForegroundColor Red
    $Confirm = Read-Host "Are you sure? Type 'YES' to confirm"
    
    if ($Confirm -eq 'YES') {
        Write-Host "Stopping and removing container..." -ForegroundColor Yellow
        docker-compose down
        
        Write-Host "Removing Docker managed volume..." -ForegroundColor Yellow
        $volumeName = "oracle-26ai-free_oracle-data"
        
        # Try to remove the volume
        docker volume rm $volumeName 2>$null
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Docker volume removed successfully!" -ForegroundColor Green
        } else {
            Write-Host "Volume may not exist or is still in use" -ForegroundColor Yellow
            Write-Host "You can manually remove it with: docker volume rm $volumeName" -ForegroundColor Yellow
        }
    } else {
        Write-Host "Operation cancelled" -ForegroundColor Yellow
    }
}

# Main script execution
switch ($Action) {
    'start'    { Start-Database }
    'stop'     { Stop-Database }
    'restart'  { Restart-Database }
    'status'   { Show-Status }
    'logs'     { Show-Logs }
    'connect'  { Connect-Database }
    'password' { Change-Password }
    'clean'    { Clean-Database }
    'help'     { Show-Help }
    default    { Show-Help }
}
