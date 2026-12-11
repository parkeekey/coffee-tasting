#Requires -Version 5.1
<#
.SYNOPSIS
    One-click Tailscale setup for Coffee Tasting
    Installs Tailscale, authenticates, and saves your Tailscale IP
    
.DESCRIPTION
    This script:
    - Checks/installs Tailscale on Windows
    - Opens interactive browser login
    - Waits for connection
    - Retrieves your Tailscale IP address
    - Saves to tailscale-ip.txt
    - Displays IP in console
#>

$ErrorActionPreference = "Stop"
$WarningPreference = "SilentlyContinue"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Coffee Tasting - Tailscale Setup" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

try {
    # Check if Tailscale is installed
    Write-Host "Checking Tailscale installation..." -ForegroundColor Yellow
    
    $tailscaleExe = "C:\Program Files\Tailscale\tailscale.exe"
    $tailscalePath = "C:\Program Files\Tailscale"
    
    if (-not (Test-Path $tailscaleExe)) {
        Write-Host "[INSTALLING] Tailscale not found. Setting up..." -ForegroundColor Yellow
        
        # Download latest Tailscale installer
        $installerUrl = "https://pkgs.tailscale.com/stable/tailscale-setup-latest.exe"
        $installerPath = "$env:TEMP\tailscale-setup.exe"
        
        Write-Host "   Downloading installer..." -ForegroundColor Gray
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        (New-Object System.Net.WebClient).DownloadFile($installerUrl, $installerPath)
        
        # Run installer silently
        Write-Host "   Running installer..." -ForegroundColor Gray
        & $installerPath /S | Out-Null
        Start-Sleep -Seconds 5
        
        # Verify installation
        if (-not (Test-Path $tailscaleExe)) {
            throw "Tailscale installation failed. Please install manually from https://tailscale.com/download"
        }
        
        Write-Host "[OK] Tailscale installed successfully`n" -ForegroundColor Green
    } else {
        Write-Host "[OK] Tailscale already installed`n" -ForegroundColor Green
    }
    
    # Check if already connected
    Write-Host "Checking Tailscale connection..." -ForegroundColor Yellow
    $status = & $tailscaleExe status 2>&1
    
    if ($status -match "logged out" -or $status -match "not logged in") {
        Write-Host "   Opening browser for authentication..." -ForegroundColor Gray
        Write-Host "   >> Click AUTHORIZE in the browser window`n" -ForegroundColor Cyan
        
        & $tailscaleExe up --hostname="CoffeeTasting-PC" 2>&1 | Out-Null
        
        # Wait for connection
        $maxWait = 60
        $waited = 0
        while ($waited -lt $maxWait) {
            Start-Sleep -Seconds 2
            $status = & $tailscaleExe status 2>&1
            if ($status -match "IPv4:\s+(\d+\.\d+\.\d+\.\d+)") {
                break
            }
            $waited += 2
        }
        
        if ($waited -ge $maxWait) {
            Write-Host "TIMEOUT: Please authenticate manually or check your browser." -ForegroundColor Yellow
        }
    } else {
        Write-Host "[OK] Already connected to Tailscale`n" -ForegroundColor Green
    }
    
    # Get Tailscale IP
    Write-Host "Retrieving Tailscale IP..." -ForegroundColor Yellow
    
    $maxRetries = 10
    $retry = 0
    $tailscaleIp = $null
    
    while ($retry -lt $maxRetries) {
        $status = & $tailscaleExe status 2>&1
        
        # Parse first line for IP address (format: "IP  hostname  user  os  status")
        if ($status -and $status[0] -match "^(\d+\.\d+\.\d+\.\d+)") {
            $tailscaleIp = $matches[1]
            break
        }
        
        $retry++
        if ($retry -lt $maxRetries) {
            Start-Sleep -Seconds 2
        }
    }
    
    if (-not $tailscaleIp) {
        throw "Could not retrieve Tailscale IP. Please check your connection and try again."
    }
    
    # Also get hostname
    $hostname = & $tailscaleExe status --self 2>&1 | Select-String "hostname" | Select-Object -First 1
    
    # Save to file
    $outputFile = "$PSScriptRoot\tailscale-ip.txt"
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    
    $content = @"
Coffee Tasting - Tailscale Connection
=====================================
Tailscale IP Address: $tailscaleIp
Hostname: CoffeeTasting-PC
Connected at: $timestamp
=====================================

Share this IP with others in your Tailscale network to access this PC.
"@
    
    $content | Out-File -FilePath $outputFile -Encoding UTF8 -Force
    
    # Display success
    Write-Host "`n[SUCCESS] Tailscale is running!" -ForegroundColor Green
    Write-Host "================================" -ForegroundColor Green
    Write-Host "  Tailscale IP: $tailscaleIp" -ForegroundColor Cyan
    Write-Host "  Hostname: CoffeeTasting-PC" -ForegroundColor Cyan
    Write-Host "================================`n" -ForegroundColor Green
    
    Write-Host "Saved to: $outputFile`n" -ForegroundColor Gray
    
    Write-Host "What to do next:" -ForegroundColor Yellow
    Write-Host "  1. Share the IP above with others" -ForegroundColor Gray
    Write-Host "  2. Access this PC at: $tailscaleIp on the Tailscale network" -ForegroundColor Gray
    Write-Host "  3. Re-run this script anytime to update the IP`n" -ForegroundColor Gray
    
} catch {
    Write-Host "`n[ERROR] $($_.Exception.Message)`n" -ForegroundColor Red
    Write-Host "Troubleshooting:" -ForegroundColor Yellow
    Write-Host "  - Make sure you have internet connection" -ForegroundColor Gray
    Write-Host "  - Check that your firewall allows Tailscale" -ForegroundColor Gray
    Write-Host "  - Visit https://tailscale.com/contact/support for help`n" -ForegroundColor Gray
    exit 1
}
