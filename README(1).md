# Scripts de PowerShell

Colección de scripts útiles para Windows.

## Scripts

| Script | Qué hace |
|---|---|
| `Info-Sistema.ps1` | Muestra un resumen del equipo (SO, CPU, RAM, discos, tiempo encendido). Con `-Guardar` lo guarda en el Escritorio. |
| `Limpiar-Temporales.ps1` | Borra archivos de la carpeta TEMP con más de N días (7 por defecto). Admite `-WhatIf` para probar sin borrar. |

## Uso

Abre PowerShell en esta carpeta y ejecuta:

```powershell
.\Info-Sistema.ps1
.\Info-Sistema.ps1 -Guardar

.\Limpiar-Temporales.ps1 -WhatIf     # solo muestra lo que borraría
.\Limpiar-Temporales.ps1 -Dias 30
```

Si Windows no deja ejecutar scripts, permite los scripts locales solo para tu usuario:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```
