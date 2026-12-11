<#
.SYNOPSIS
    Muestra un resumen del equipo y, opcionalmente, lo guarda en un archivo.

.DESCRIPTION
    Recoge nombre del equipo, usuario, sistema operativo, CPU, memoria RAM,
    espacio en los discos y tiempo encendido.

.PARAMETER Guardar
    Si se indica, guarda el informe en un archivo .txt en el Escritorio.

.EXAMPLE
    .\Info-Sistema.ps1
    .\Info-Sistema.ps1 -Guardar
#>
[CmdletBinding()]
param(
    [switch]$Guardar
)

$so    = Get-CimInstance Win32_OperatingSystem
$cpu   = Get-CimInstance Win32_Processor | Select-Object -First 1
$equipo = Get-CimInstance Win32_ComputerSystem

$ramTotalGB = [math]::Round($equipo.TotalPhysicalMemory / 1GB, 1)
$ramLibreGB = [math]::Round($so.FreePhysicalMemory * 1KB / 1GB, 1)
$encendido  = (Get-Date) - $so.LastBootUpTime

$discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    [PSCustomObject]@{
        Unidad      = $_.DeviceID
        'Total (GB)' = [math]::Round($_.Size / 1GB, 1)
        'Libre (GB)' = [math]::Round($_.FreeSpace / 1GB, 1)
        'Libre (%)'  = [math]::Round(($_.FreeSpace / $_.Size) * 100, 0)
    }
}

$informe = @"
===== INFORME DEL SISTEMA - $(Get-Date -Format 'dd/MM/yyyy HH:mm') =====
Equipo         : $env:COMPUTERNAME
Usuario        : $env:USERNAME
Sistema        : $($so.Caption) ($($so.OSArchitecture))
Versión        : $($so.Version)
Procesador     : $($cpu.Name.Trim())
RAM total      : $ramTotalGB GB
RAM libre      : $ramLibreGB GB
Encendido hace : $($encendido.Days) días, $($encendido.Hours) h, $($encendido.Minutes) min

Discos:
$($discos | Format-Table -AutoSize | Out-String)
"@

Write-Host $informe

if ($Guardar) {
    $ruta = Join-Path ([Environment]::GetFolderPath('Desktop')) "Informe_$env:COMPUTERNAME`_$(Get-Date -Format 'yyyyMMdd_HHmm').txt"
    $informe | Out-File -FilePath $ruta -Encoding utf8
    Write-Host "Informe guardado en: $ruta" -ForegroundColor Green
}
