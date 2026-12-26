# ─────────────────────────────────────────────────────────────
# Script:     01-verificar-host.ps1
# Módulo:     M2-1 · Host Hyper-V (Fase E2a)
# Impacto:    [READ-ONLY] Solo lectura, no modifica nada en el host
# Uso:        .\01-verificar-host.ps1
# Requisito:  Host de laboratorio Windows con Hyper-V (PowerShell administrador para Get-VM/Get-NetNat)
#             (AMD: Windows 11 / Server 2022+ y VM >= 9.3; Intel: Windows 10 / Server 2016+ y VM >= 8.0)
# Estado:     🟦 PROPUESTO — no ejecutado
# Ejecuta en: host de laboratorio Windows · PowerShell como administrador
# ─────────────────────────────────────────────────────────────

# Comprobación previa de solo lectura del host Hyper-V antes de crear conmutadores, NAT o VMs.
# No crea, no modifica ni elimina ningún recurso.

Write-Host "=== 1. Versión de Windows ===" -ForegroundColor Cyan
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsBuildNumber

Write-Host "=== 2. Hyper-V y virtualización en firmware ===" -ForegroundColor Cyan
Get-ComputerInfo | Select-Object HyperVRequirementVirtualizationFirmwareEnabled, HyperVisorPresent
systeminfo | Select-String "Hyper-V"

Write-Host "=== 3. Versiones de configuración de VM soportadas por el host ===" -ForegroundColor Cyan
Get-VMHostSupportedVersion
# Recordatorio Microsoft: AMD exige versión >= 9.3; Intel exige >= 8.0

Write-Host "=== 4. VMs existentes y versión de configuración ===" -ForegroundColor Cyan
Get-VM | Select-Object Name, Version, State

Write-Host "=== 5. Conmutadores virtuales existentes ===" -ForegroundColor Cyan
Get-VMSwitch | Select-Object Name, SwitchType

Write-Host "=== 6. Redes NAT existentes (comprobar antes de usar New-NetNat) ===" -ForegroundColor Cyan
$nats = Get-NetNat
if ($nats) {
    $nats | Select-Object Name, InternalIPInterfaceAddressPrefix
    Write-Warning "Ya existe al menos una red NetNat en el host. Windows solo admite una red NAT interna por host; revisa posibles conflictos antes de ejecutar 02-crear-vms-lab.ps1."
} else {
    Write-Host "Sin redes NetNat activas: es seguro crear lab-nat." -ForegroundColor Green
}

Write-Host "=== 7. Exposición de virtualización anidada en VMs existentes ===" -ForegroundColor Cyan
Get-VM | ForEach-Object {
    $vm = $_.Name
    Get-VMProcessor -VMName $vm | Select-Object @{ Name = 'VM'; Expression = { $vm } }, ExposeVirtualizationExtensions
}
