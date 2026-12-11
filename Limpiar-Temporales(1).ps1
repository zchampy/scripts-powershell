<#
.SYNOPSIS
    Borra archivos temporales antiguos de la carpeta TEMP del usuario.

.DESCRIPTION
    Elimina los archivos de $env:TEMP con más de N días de antigüedad y
    muestra cuánto espacio se ha liberado. Los archivos en uso se omiten.
    Usa -WhatIf para ver qué se borraría sin borrar nada.

.PARAMETER Dias
    Antigüedad mínima (en días) de los archivos a borrar. Por defecto, 7.

.EXAMPLE
    .\Limpiar-Temporales.ps1 -WhatIf
    .\Limpiar-Temporales.ps1
    .\Limpiar-Temporales.ps1 -Dias 30
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateRange(1, 3650)]
    [int]$Dias = 7
)

$carpeta = $env:TEMP
$limite  = (Get-Date).AddDays(-$Dias)

Write-Host "Buscando archivos en $carpeta con más de $Dias días..." -ForegroundColor Cyan

$archivos = Get-ChildItem -Path $carpeta -File -Recurse -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -lt $limite }

if (-not $archivos) {
    Write-Host "No hay archivos que borrar." -ForegroundColor Green
    return
}

$borrados = 0
$bytes    = 0

foreach ($archivo in $archivos) {
    if ($PSCmdlet.ShouldProcess($archivo.FullName, "Eliminar")) {
        try {
            $tamano = $archivo.Length
            Remove-Item -LiteralPath $archivo.FullName -Force -ErrorAction Stop
            $borrados++
            $bytes += $tamano
        }
        catch {
            Write-Verbose "Omitido (en uso o sin permisos): $($archivo.FullName)"
        }
    }
}

if (-not $WhatIfPreference) {
    $mb = [math]::Round($bytes / 1MB, 2)
    Write-Host "Archivos borrados: $borrados de $($archivos.Count)" -ForegroundColor Green
    Write-Host "Espacio liberado : $mb MB" -ForegroundColor Green
}
