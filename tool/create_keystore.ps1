#!/usr/bin/env pwsh
<#
.SYNOPSIS
    MantraCount — Android Release Signing Setup
    Run this ONCE to generate the upload keystore for Play Store submission.

.DESCRIPTION
    Creates upload-keystore.jks and key.properties.
    Keep both files PRIVATE — never commit to git.

.USAGE
    cd "h:\Freelancing\Demo\Projects\Mobile Applications\mantracounter"
    .\tool\create_keystore.ps1
#>

Write-Host "MantraCount — Keystore Generator" -ForegroundColor Yellow
Write-Host "=================================" -ForegroundColor Yellow
Write-Host ""

# Prompt for details
$alias       = Read-Host "Key alias (e.g. upload)"
$storePass   = Read-Host "Keystore password (min 6 chars)"
$keyPass     = Read-Host "Key password (min 6 chars)"
$name        = Read-Host "Your full name"
$org         = Read-Host "Organisation (e.g. MantraCount)"
$city        = Read-Host "City"
$state       = Read-Host "State (e.g. MH)"
$country     = Read-Host "Country code (e.g. IN)"

$keystorePath = ".\android\upload-keystore.jks"
$propsPath    = ".\android\key.properties"

Write-Host ""
Write-Host "Generating keystore at $keystorePath ..." -ForegroundColor Cyan

# Run keytool (bundled with Java/Android SDK)
$dname = "CN=$name, OU=$org, O=$org, L=$city, ST=$state, C=$country"
keytool -genkey -v `
    -keystore $keystorePath `
    -alias $alias `
    -keyalg RSA `
    -keysize 2048 `
    -validity 10000 `
    -storepass $storePass `
    -keypass $keyPass `
    -dname $dname

if ($LASTEXITCODE -ne 0) {
    Write-Error "keytool failed. Make sure Java (JDK 17+) is on your PATH."
    exit 1
}

# Write key.properties (referenced by build.gradle.kts)
$props = @"
storePassword=$storePass
keyPassword=$keyPass
keyAlias=$alias
storeFile=../upload-keystore.jks
"@
$props | Out-File -FilePath $propsPath -Encoding UTF8

Write-Host ""
Write-Host "✅ Keystore created: $keystorePath" -ForegroundColor Green
Write-Host "✅ Properties file:  $propsPath" -ForegroundColor Green
Write-Host ""
Write-Host "⚠️  IMPORTANT:" -ForegroundColor Red
Write-Host "   - Add both files to .gitignore immediately" -ForegroundColor Red
Write-Host "   - Back up upload-keystore.jks in a SAFE location" -ForegroundColor Red
Write-Host "   - Google cannot recover a lost upload key" -ForegroundColor Red
