<#
Windows Health Check
Autor: ISI
Descripción: Revisión básica de servidores Windows
Fecha: 2026-02-12
#>

# Rutas
$BasePath   = Split-Path $PSScriptRoot -Parent
$LogPath    = Join-Path $BasePath "logs"
$ReportPath = Join-Path $BasePath "reports"

# Crear carpetas si no existen
New-Item $LogPath -ItemType Directory -Force | Out-Null
New-Item $ReportPath -ItemType Directory -Force | Out-Null

# Archivo de reporte
$Date   = Get-Date -Format "yyyyMMdd_HHmm"
$Report = Join-Path $ReportPath "health_$Date.txt"

# Encabezado
"==== WINDOWS HEALTH CHECK ====" | Out-File $Report

# --- DISCO ---
"`n--- DISK ---" | Out-File $Report -Append
Get-PSDrive -PSProvider FileSystem |
Select Name, @{N="FreeGB";E={[math]::Round($_.Free/1GB,2)}} |
Out-File $Report -Append

# --- MEMORIA / CPU ---
"`n--- MEMORY ---" | Out-File $Report -Append
Get-CimInstance Win32_OperatingSystem |
Select TotalVisibleMemorySize, FreePhysicalMemory |
Out-File $Report -Append

# --- SERVICIOS DETENIDOS ---
"`n--- STOPPED SERVICES ---" | Out-File $Report -Append
Get-Service -ErrorAction SilentlyContinue |
Where-Object {$_.Status -ne "Running"} |
Select Name, Status |
Out-File $Report -Append

# Mensaje final
"`nReporte generado: $Report" | Out-File $Report -Append
Write-Host "✅ Reporte generado en: $Report"
