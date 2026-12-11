#Requires -Version 5.1
<#
.SYNOPSIS
    One-click startup for Coffee Tasting
    Ensures Tailscale is connected, then starts dev server
    
.DESCRIPTION
    This script:
    - Verifies Tailscale is running and connected
    - Starts the dev server on all interfaces
    - Shows you all the access URLs
#>

$ErrorActionPreference = "Stop"
$WarningPreference = "SilentlyContinue"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Coffee Tasting - Full Startup" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

try {
    # Step 1: Ensure Tailscale is running
    Write-Host "Step 1: Checking Tailscale..." -ForegroundColor Yellow
    
    $tailscaleExe = "C:\Program Files\Tailscale\tailscale.exe"
    
    if (-not (Test-Path $tailscaleExe)) {
        throw "Tailscale not found. Run setup-tailscale.ps1 first."
    }
    
    # Check if service is running
    $tailscaleService = Get-Service -Name "Tailscale" -ErrorAction SilentlyContinue
    if ($tailscaleService -and $tailscaleService.Status -ne "Running") {
        Write-Host "   Starting Tailscale service..." -ForegroundColor Gray
        Start-Service -Name "Tailscale" -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 3
    }
    
    # Check connection status
    $status = & $tailscaleExe status 2>&1
    
    if ($status -match "logged out" -or $status -match "not logged in") {
        Write-Host "   WARNING: Tailscale not authenticated. Opening browser..." -ForegroundColor Yellow
        Write-Host "   >> Click AUTHORIZE in the browser`n" -ForegroundColor Cyan
        & $tailscaleExe up --hostname="CoffeeTasting-PC" 2>&1 | Out-Null
        Start-Sleep -Seconds 5
    }
    
    # Get the Tailscale IP
    $status = & $tailscaleExe status 2>&1
    if ($status -and $status[0] -match "^(\d+\.\d+\.\d+\.\d+)") {
        $tailscaleIp = $matches[1]
        Write-Host "[OK] Tailscale connected: $tailscaleIp`n" -ForegroundColor Green
    } else {
        Write-Host "[WARNING] Could not detect Tailscale IP, but continuing...`n" -ForegroundColor Yellow
        $tailscaleIp = "unknown"
    }
    
    # Step 2: Kill any existing dev servers
    Write-Host "Step 2: Preparing dev server..." -ForegroundColor Yellow
    
    $existingNodes = Get-Process node -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*vite*" -or $_.CommandLine -like "*dev*" }
    if ($existingNodes) {
        Write-Host "   Stopping existing dev servers..." -ForegroundColor Gray
        $existingNodes | ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
        Start-Sleep -Seconds 2
    }
    
    # Step 3: Start the dev server
    Write-Host "Step 3: Starting dev server..`n" -ForegroundColor Yellow
    
    $projectRoot = $PSScriptRoot
    Set-Location $projectRoot
    
    # Start dev server using cmd.exe (npm.cmd wrapper)
    $devServerProcess = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "npm", "run", "dev" -NoNewWindow -PassThru
    
    # Wait for it to be ready
    Start-Sleep -Seconds 8
    
    # Verify it's listening
    $portCheck = netstat -ano 2>$null | Select-String ":3000.*LISTENING"
    
    if ($portCheck) {
        Write-Host "[OK] Dev server is running on port 3000`n" -ForegroundColor Green
    } else {
        Write-Host "[WARNING] Dev server may not be responding yet. Give it a moment...`n" -ForegroundColor Yellow
    }
    
    # Step 4: Display access URLs
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  COFFEE TASTING IS READY!" -ForegroundColor Green
    Write-Host "========================================`n" -ForegroundColor Green
    
    Write-Host "Access URLs:" -ForegroundColor Cyan
    Write-Host "  Local (this PC):        http://localhost:3000/" -ForegroundColor White
    Write-Host "  Tailscale ($tailscaleIp): http://$tailscaleIp`:3000/" -ForegroundColor Cyan
    Write-Host "  Network (LAN):          http://192.168.1.27:3000/`n" -ForegroundColor Gray
    
    Write-Host "Dev server is running. This window will stay open." -ForegroundColor Gray
    Write-Host "Press Ctrl+C to stop everything.`n" -ForegroundColor Gray
    
    # Keep the script running so server stays alive
    Wait-Process -Id $devServerProcess.Id
    
} catch {
    Write-Host "`n[ERROR] $($_.Exception.Message)`n" -ForegroundColor Red
    Write-Host "Troubleshooting:" -ForegroundColor Yellow
    Write-Host "  - Run setup-tailscale.ps1 first" -ForegroundColor Gray
    Write-Host "  - Make sure npm is installed" -ForegroundColor Gray
    Write-Host "  - Check your internet connection`n" -ForegroundColor Gray
    Read-Host "Press Enter to close"
    exit 1
}
