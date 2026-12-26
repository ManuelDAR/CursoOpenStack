# ─────────────────────────────────────────────────────────────
# Script:     02-crear-vms-lab.ps1
# Módulo:     M2-1 / M2-2 · Host Hyper-V (Fase E2a · Perfil A todo en uno)
# Impacto:    [DESTRUCTIVO-POTENCIAL] Crea conmutadores, red NAT, VM y discos VHDX
#             ⛔ PIDE CONFIRMACIÓN AL AUTOR antes de ejecutar con -WhatIf:$false
# Uso:        .\02-crear-vms-lab.ps1                                   (simulación por defecto: -WhatIf)
#             .\02-crear-vms-lab.ps1 -VmPath "D:\VMsLab" -MemoryGB 16 -CpuCount 6 -SwiftDiskSizeGB 15 -WhatIf:$false
# Requisito:  Host de laboratorio Windows con Hyper-V; PowerShell como administrador
# Estado:     🟦 PROPUESTO — no ejecutado
# Ejecuta en: host de laboratorio Windows · PowerShell como administrador
# Reversión:  Stop-VM / Remove-VM, Remove-NetNat, Remove-VMSwitch y borrado manual de los .vhdx
# ─────────────────────────────────────────────────────────────

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$VmName = "lab-aio",
    [string]$VmPath = (Join-Path $env:PUBLIC "Documents\Hyper-V\Virtual Machines"),
    [int]$MemoryGB = 16,              # estimación recomendada Perfil A (mínimo Kolla 2024.1: 8 GB)
    [int]$CpuCount = 6,               # deja siempre núcleos libres para el host
    [int]$OsDiskSizeGB = 100,         # disco del sistema operativo e imágenes de contenedores
    [int]$CinderDiskSizeGB = 50,      # disco fijo dedicado para VG LVM cinder-volumes
    [ValidateRange(1, 16)]
    [int]$SwiftDiskCount = 3,         # valor por defecto: 3 discos dedicados para 3 réplicas de Swift
    [int]$SwiftDiskSizeGB = 15,       # parámetro configurable (GB por disco VHDX de Swift; ajustar según espacio libre)
    [string]$MgmtSwitchName = "lab-mgmt",
    [string]$ProviderSwitchName = "lab-provider",
    [string]$NatName = "lab-nat",
    [string]$MgmtSubnet = "172.16.10.0/24",
    [string]$MgmtHostIP = "172.16.10.1",
    [string]$ProviderHostIP = "172.16.30.1",
    [switch]$WhatIf = $true           # simulación por defecto: no modifica el host
)

$memoryBytes = [int64]$MemoryGB * 1GB
$osDiskBytes = [int64]$OsDiskSizeGB * 1GB
$cinderDiskBytes = [int64]$CinderDiskSizeGB * 1GB
$swiftDiskBytes = [int64]$SwiftDiskSizeGB * 1GB
$vmDiskDir = Join-Path $VmPath $VmName

if ($WhatIf) {
    Write-Host "[SIMULACIÓN] No se creará ningún recurso. Ejecuta con -WhatIf:`$false tras revisar los parámetros." -ForegroundColor Yellow
}

# ── 1. Comprobación previa de conflicto NetNat (Microsoft limita a 1 NetNat por host) ──
$existingNats = Get-NetNat -ErrorAction SilentlyContinue
if ($existingNats -and -not ($existingNats | Where-Object { $_.Name -eq $NatName })) {
    Write-Warning "Ya existe otra red NetNat en el host ($($existingNats.Name -join ', ')). Windows solo admite una red NAT interna por host; resuelve el conflicto antes de continuar."
    if (-not $WhatIf) {
        throw "Abortado para evitar conflicto con una red NetNat preexistente."
    }
}

# ── 2. Conmutadores virtuales y red NAT del laboratorio ──────
if (-not (Get-VMSwitch -Name $MgmtSwitchName -ErrorAction SilentlyContinue)) {
    New-VMSwitch -Name $MgmtSwitchName -SwitchType Internal -WhatIf:$WhatIf
}
if (-not (Get-VMSwitch -Name $ProviderSwitchName -ErrorAction SilentlyContinue)) {
    New-VMSwitch -Name $ProviderSwitchName -SwitchType Internal -WhatIf:$WhatIf
}

if (-not $WhatIf) {
    $ifMgmt = (Get-NetAdapter -Name "vEthernet ($MgmtSwitchName)").ifIndex
    if (-not (Get-NetIPAddress -InterfaceIndex $ifMgmt -IPAddress $MgmtHostIP -ErrorAction SilentlyContinue)) {
        New-NetIPAddress -IPAddress $MgmtHostIP -PrefixLength 24 -InterfaceIndex $ifMgmt
    }
    if (-not (Get-NetNat -Name $NatName -ErrorAction SilentlyContinue)) {
        New-NetNat -Name $NatName -InternalIPInterfaceAddressPrefix $MgmtSubnet
    }

    $ifProv = (Get-NetAdapter -Name "vEthernet ($ProviderSwitchName)").ifIndex
    if (-not (Get-NetIPAddress -InterfaceIndex $ifProv -IPAddress $ProviderHostIP -ErrorAction SilentlyContinue)) {
        New-NetIPAddress -IPAddress $ProviderHostIP -PrefixLength 24 -InterfaceIndex $ifProv
    }
} else {
    Write-Host "[SIMULACIÓN] Se asignaría $MgmtHostIP/24 a vEthernet ($MgmtSwitchName), NAT $NatName ($MgmtSubnet) y $ProviderHostIP/24 a vEthernet ($ProviderSwitchName)." -ForegroundColor Yellow
}

# ── 3. Creación de la VM Perfil A (Generación 2, sin Secure Boot, memoria estática, anidación) ──
New-VM -Name $VmName -Generation 2 -Path $VmPath -MemoryStartupBytes $memoryBytes -SwitchName $MgmtSwitchName -WhatIf:$WhatIf
Set-VMFirmware -VMName $VmName -EnableSecureBoot Off -WhatIf:$WhatIf
Set-VMMemory -VMName $VmName -StartupBytes $memoryBytes -DynamicMemoryEnabled $false -WhatIf:$WhatIf
Set-VMProcessor -VMName $VmName -Count $CpuCount -ExposeVirtualizationExtensions $true -WhatIf:$WhatIf

# Segunda NIC (red externa/proveedor) y MAC address spoofing en ambas NIC
Add-VMNetworkAdapter -VMName $VmName -SwitchName $ProviderSwitchName -WhatIf:$WhatIf
Set-VMNetworkAdapter -VMName $VmName -MacAddressSpoofing On -WhatIf:$WhatIf

# Desactivar Time Synchronization de Hyper-V para delegar el reloj en chrony dentro de Ubuntu
if (-not $WhatIf) {
    Get-VMIntegrationService -VMName $VmName |
        Where-Object { $_.Id -like "*2497F4DE-E9FA-4204-80E4-4B75C46419C0" } |
        Disable-VMIntegrationService
} else {
    Write-Host "[SIMULACIÓN] Se desactivaría el servicio de integración Time Synchronization en $VmName para evitar conflictos con chrony." -ForegroundColor Yellow
}

# ── 4. Creación de discos VHDX (SO + Cinder LVM + Swift XFS) ──
$osVhd = Join-Path $vmDiskDir "os.vhdx"
$cinderVhd = Join-Path $vmDiskDir "cinder.vhdx"

if (-not $WhatIf) {
    if (-not (Test-Path $vmDiskDir)) { New-Item -ItemType Directory -Path $vmDiskDir -Force | Out-Null }
    New-VHD -Path $osVhd -SizeBytes $osDiskBytes -Dynamic
    Add-VMHardDiskDrive -VMName $VmName -Path $osVhd

    New-VHD -Path $cinderVhd -SizeBytes $cinderDiskBytes -Fixed
    Add-VMHardDiskDrive -VMName $VmName -Path $cinderVhd

    for ($i = 0; $i -lt $SwiftDiskCount; $i++) {
        $swiftVhd = Join-Path $vmDiskDir "swift-d${i}.vhdx"
        New-VHD -Path $swiftVhd -SizeBytes $swiftDiskBytes -Dynamic
        Add-VMHardDiskDrive -VMName $VmName -Path $swiftVhd
    }
} else {
    Write-Host "[SIMULACIÓN] Se crearían en ${vmDiskDir}: os.vhdx (${OsDiskSizeGB} GB dinámico), cinder.vhdx (${CinderDiskSizeGB} GB fijo) y ${SwiftDiskCount} disco(s) Swift de ${SwiftDiskSizeGB} GB." -ForegroundColor Yellow
}

Write-Host "Definición de la VM '$VmName' lista (${MemoryGB} GB RAM estática, ${CpuCount} vCPU, ${SwiftDiskCount} disco(s) Swift)." -ForegroundColor Green
Write-Host "Verifica el resultado con Get-VM, Get-VMHardDiskDrive, Get-VMSwitch y Get-NetNat." -ForegroundColor Green
