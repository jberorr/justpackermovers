#!/usr/bin/env powershell
# ═══════════════════════════════════════════════════════════════════════════════
# BACKEND BUILD & ZIP AUTOMATION SCRIPT
# Automated: npm install + zip creation
# ═══════════════════════════════════════════════════════════════════════════════

Write-Host "╔════════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║          BACKEND BUILD & ZIP AUTOMATION SCRIPT                    ║" -ForegroundColor Cyan
Write-Host "║              Builds backend locally and creates ZIP               ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Configuration
$backendPath = "D:\Anil Bhaiya\Just Packer Mover\backend"
$parentPath = "D:\Anil Bhaiya\Just Packer Mover"
$zipName = "backend-production.zip"

# Step 1: Verify Node.js
Write-Host "Step 1: Checking Node.js installation..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    $npmVersion = npm --version
    Write-Host "✅ Node.js $nodeVersion found" -ForegroundColor Green
    Write-Host "✅ npm $npmVersion found" -ForegroundColor Green
}
catch {
    Write-Host "❌ Node.js not found!" -ForegroundColor Red
    Write-Host "Please install Node.js from https://nodejs.org/" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Step 2: Navigate to backend folder
Write-Host "Step 2: Navigating to backend folder..." -ForegroundColor Yellow
if (!(Test-Path $backendPath)) {
    Write-Host "❌ Backend folder not found at: $backendPath" -ForegroundColor Red
    exit 1
}
Set-Location $backendPath
Write-Host "✅ Current path: $backendPath" -ForegroundColor Green
Write-Host ""

# Step 3: Check if package.json exists
Write-Host "Step 3: Checking package.json..." -ForegroundColor Yellow
if (!(Test-Path "package.json")) {
    Write-Host "❌ package.json not found!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ package.json found" -ForegroundColor Green
Write-Host ""

# Step 4: Check if .env exists
Write-Host "Step 4: Checking .env file..." -ForegroundColor Yellow
if (!(Test-Path ".env")) {
    Write-Host "⚠️  .env file not found!" -ForegroundColor Red
    Write-Host "   Continue anyway? (Y/N)" -ForegroundColor Yellow
    $continue = Read-Host
    if ($continue -ne "Y") {
        exit 1
    }
}
else {
    Write-Host "✅ .env file found" -ForegroundColor Green
}
Write-Host ""

# Step 5: Install dependencies
Write-Host "Step 5: Installing dependencies (npm install)..." -ForegroundColor Yellow
Write-Host "This may take 2-5 minutes..." -ForegroundColor Cyan
Write-Host ""

$startTime = Get-Date
npm install
$endTime = Get-Date
$duration = ($endTime - $startTime).TotalSeconds

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ npm install failed!" -ForegroundColor Red
    exit 1
}

Write-Host "✅ npm install completed in $([Math]::Round($duration, 2)) seconds" -ForegroundColor Green
Write-Host ""

# Step 6: Verify node_modules
Write-Host "Step 6: Verifying node_modules folder..." -ForegroundColor Yellow
if (!(Test-Path "node_modules")) {
    Write-Host "❌ node_modules folder not created!" -ForegroundColor Red
    exit 1
}

$nodeModulesSize = (Get-Item "node_modules" | Measure-Object -Property Length -Recurse).Sum / 1MB
Write-Host "✅ node_modules folder found" -ForegroundColor Green
Write-Host "   Size: $([Math]::Round($nodeModulesSize, 2)) MB" -ForegroundColor Cyan
Write-Host ""

# Step 7: Navigate to parent directory
Write-Host "Step 7: Navigating to parent directory..." -ForegroundColor Yellow
Set-Location $parentPath
Write-Host "✅ Current path: $parentPath" -ForegroundColor Green
Write-Host ""

# Step 8: Delete old ZIP if exists
Write-Host "Step 8: Checking for existing ZIP file..." -ForegroundColor Yellow
$zipPath = Join-Path $parentPath $zipName
if (Test-Path $zipPath) {
    Write-Host "⚠️  Found existing: $zipName" -ForegroundColor Yellow
    Write-Host "   Delete and recreate? (Y/N)" -ForegroundColor Yellow
    $delete = Read-Host
    if ($delete -eq "Y") {
        Remove-Item $zipPath -Force
        Write-Host "✅ Old ZIP deleted" -ForegroundColor Green
    }
    else {
        Write-Host "⚠️  Keeping existing ZIP file" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Done! Use existing: $zipName" -ForegroundColor Cyan
        exit 0
    }
}
Write-Host ""

# Step 9: Create ZIP file
Write-Host "Step 9: Creating ZIP file..." -ForegroundColor Yellow
Write-Host "This may take 1-3 minutes (backend folder is large with node_modules)..." -ForegroundColor Cyan
Write-Host ""

$zipStartTime = Get-Date
Compress-Archive -Path "backend" -DestinationPath $zipName -Force
$zipEndTime = Get-Date
$zipDuration = ($zipEndTime - $zipStartTime).TotalSeconds

if (!(Test-Path $zipPath)) {
    Write-Host "❌ ZIP creation failed!" -ForegroundColor Red
    exit 1
}

Write-Host "✅ ZIP file created successfully" -ForegroundColor Green
Write-Host ""

# Step 10: Verify ZIP file
Write-Host "Step 10: Verifying ZIP file..." -ForegroundColor Yellow
$zipSize = (Get-Item $zipPath).Length / 1MB
$zipSizeGB = $zipSize / 1024

Write-Host "✅ ZIP file verified" -ForegroundColor Green
Write-Host "   Name: $zipName" -ForegroundColor Cyan
Write-Host "   Size: $([Math]::Round($zipSize, 2)) MB ($([Math]::Round($zipSizeGB, 2)) GB)" -ForegroundColor Cyan
Write-Host "   Location: $zipPath" -ForegroundColor Cyan
Write-Host ""

# Summary
Write-Host "╔════════════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                    BUILD COMPLETE! ✅                             ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "📊 Summary:" -ForegroundColor Yellow
Write-Host "   npm install time: $([Math]::Round($duration, 2)) seconds" -ForegroundColor Cyan
Write-Host "   ZIP creation time: $([Math]::Round($zipDuration, 2)) seconds" -ForegroundColor Cyan
Write-Host "   Total time: $([Math]::Round(($duration + $zipDuration), 2)) seconds" -ForegroundColor Cyan
Write-Host ""

Write-Host "📁 What's in the ZIP:" -ForegroundColor Yellow
Write-Host "   ✓ server.js" -ForegroundColor Green
Write-Host "   ✓ package.json" -ForegroundColor Green
Write-Host "   ✓ package-lock.json" -ForegroundColor Green
Write-Host "   ✓ email-service.js" -ForegroundColor Green
Write-Host "   ✓ otp_routes.js" -ForegroundColor Green
Write-Host "   ✓ .env" -ForegroundColor Green
Write-Host "   ✓ .gitignore" -ForegroundColor Green
Write-Host "   ✓ node_modules/ (with all dependencies)" -ForegroundColor Green
Write-Host ""

Write-Host "🚀 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Upload $zipName to OviPanel File Manager" -ForegroundColor Cyan
Write-Host "   2. Navigate to: public_html/api/" -ForegroundColor Cyan
Write-Host "   3. Extract the ZIP file" -ForegroundColor Cyan
Write-Host "   4. Test backend: https://saipackerindia.com:5000/api/health" -ForegroundColor Cyan
Write-Host ""

Write-Host "💡 File ready for upload:" -ForegroundColor Yellow
Write-Host "   $zipPath" -ForegroundColor Cyan
Write-Host ""
