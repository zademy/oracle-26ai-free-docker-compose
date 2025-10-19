# =====================================================
# Script: Configure Windows Firewall for Oracle Database
# Description: Allows inbound connections on port 1521
# Usage: Run as Administrator
# =====================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Oracle Database Firewall Configuration" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please:" -ForegroundColor Yellow
    Write-Host "1. Right-click on PowerShell" -ForegroundColor Yellow
    Write-Host "2. Select 'Run as Administrator'" -ForegroundColor Yellow
    Write-Host "3. Run this script again" -ForegroundColor Yellow
    Write-Host ""
    pause
    exit 1
}

Write-Host "Running as Administrator - OK" -ForegroundColor Green
Write-Host ""

# Remove existing rule if it exists
Write-Host "Checking for existing firewall rule..." -ForegroundColor Yellow
$existingRule = Get-NetFirewallRule -DisplayName "Oracle Database 1521" -ErrorAction SilentlyContinue

if ($existingRule) {
    Write-Host "Found existing rule, removing..." -ForegroundColor Yellow
    Remove-NetFirewallRule -DisplayName "Oracle Database 1521"
    Write-Host "Existing rule removed - OK" -ForegroundColor Green
} else {
    Write-Host "No existing rule found" -ForegroundColor Gray
}

Write-Host ""

# Create new firewall rule
Write-Host "Creating firewall rule for Oracle Database..." -ForegroundColor Yellow

try {
    New-NetFirewallRule `
        -DisplayName "Oracle Database 1521" `
        -Description "Allow inbound connections to Oracle Database on port 1521" `
        -Direction Inbound `
        -Protocol TCP `
        -LocalPort 1521 `
        -Action Allow `
        -Profile Any `
        -Enabled True | Out-Null
    
    Write-Host "Firewall rule created successfully!" -ForegroundColor Green
} catch {
    Write-Host "Error creating firewall rule: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Configuration Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Firewall Rule Details:" -ForegroundColor White
Write-Host "  Name: Oracle Database 1521" -ForegroundColor Gray
Write-Host "  Port: 1521 (TCP)" -ForegroundColor Gray
Write-Host "  Direction: Inbound" -ForegroundColor Gray
Write-Host "  Action: Allow" -ForegroundColor Gray
Write-Host "  Profile: Domain, Private, Public" -ForegroundColor Gray
Write-Host ""

# Verify the rule
Write-Host "Verifying firewall rule..." -ForegroundColor Yellow
$newRule = Get-NetFirewallRule -DisplayName "Oracle Database 1521" -ErrorAction SilentlyContinue

if ($newRule) {
    Write-Host "Firewall rule verified and active - OK" -ForegroundColor Green
    Write-Host ""
    
    # Display rule details
    $ruleDetails = $newRule | Get-NetFirewallPortFilter
    Write-Host "Rule Status:" -ForegroundColor White
    Write-Host "  Enabled: $($newRule.Enabled)" -ForegroundColor Gray
    Write-Host "  Protocol: $($ruleDetails.Protocol)" -ForegroundColor Gray
    Write-Host "  Local Port: $($ruleDetails.LocalPort)" -ForegroundColor Gray
} else {
    Write-Host "Could not verify firewall rule" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Testing Connectivity" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get local IP addresses
Write-Host "Local IP Addresses:" -ForegroundColor Yellow
Get-NetIPAddress -AddressFamily IPv4 | 
    Where-Object { $_.InterfaceAlias -notlike "*Loopback*" -and $_.IPAddress -notlike "169.254.*" } |
    ForEach-Object {
        Write-Host "  $($_.InterfaceAlias): $($_.IPAddress)" -ForegroundColor Gray
    }

Write-Host ""
Write-Host "Testing local connection..." -ForegroundColor Yellow
$localTest = Test-NetConnection -ComputerName localhost -Port 1521 -WarningAction SilentlyContinue

if ($localTest.TcpTestSucceeded) {
    Write-Host "Local connection successful (localhost:1521) - OK" -ForegroundColor Green
} else {
    Write-Host "Local connection failed" -ForegroundColor Red
    Write-Host "  Make sure Docker container is running: docker ps" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Next Steps" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "From another computer on your network, try:" -ForegroundColor White
Write-Host ""
Write-Host "  1. Test connectivity:" -ForegroundColor Yellow
Write-Host "     telnet YOUR_IP 1521" -ForegroundColor Gray
Write-Host "     (Replace YOUR_IP with your server IP)" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  2. Connect with SQL*Plus:" -ForegroundColor Yellow
Write-Host "     sqlplus devuser/DevPassword123@//YOUR_IP:1521/FREEPDB1" -ForegroundColor Gray
Write-Host "     (Replace YOUR_IP with your server IP)" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  3. JDBC Connection String:" -ForegroundColor Yellow
Write-Host "     jdbc:oracle:thin:@//YOUR_IP:1521/FREEPDB1" -ForegroundColor Gray
Write-Host "     (Replace YOUR_IP with your server IP)" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Replace YOUR_IP with one of the IP addresses shown above" -ForegroundColor Cyan
Write-Host ""
Read-Host "Press Enter to exit"
