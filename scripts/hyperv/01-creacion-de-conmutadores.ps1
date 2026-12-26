
# ─────────────────────────────────────────────────────────────
# Script:     02-crear-redes-lab.ps1
# Modulo:     M2-1 - Host Hyper-V
# Fase:       E2a
# Impacto:    [MODIFICA] Crea switches, direcciones IP y NAT
# Ejecuta en: Host Windows - PowerShell administrador
# Plataforma: AMD Ryzen 9 5950X
# ─────────────────────────────────────────────────────────────

$ErrorActionPreference = "Stop"

# Configuracion de redes
$mgmtSwitch = "lab-mgmt"
$mgmtIP     = "172.16.10.1"
$mgmtPrefix = 24
$mgmtSubnet = "172.16.10.0/24"

$provSwitch = "lab-provider"
$provIP     = "172.16.30.1"
$provPrefix = 24

$natName    = "lab-nat"

Write-Host "`n=== 1. Verificacion previa ===" -ForegroundColor Cyan

# Comprobar privilegios de administrador
$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)

if (-not $principal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)) {
    throw "Ejecuta PowerShell como administrador."
}

# Comprobar modulo Hyper-V
Import-Module Hyper-V

# Comprobar que no exista otra red NAT
$nats = @(Get-NetNat)

if ($nats.Count -gt 0) {
    $nats | Format-Table Name, InternalIPInterfaceAddressPrefix
    throw "Ya existe una red NAT. Revisar antes de continuar."
}

# Comprobar que los switches no existan previamente
$existingSwitches = @(Get-VMSwitch)

foreach ($name in @($mgmtSwitch, $provSwitch)) {
    if ($existingSwitches.Name -contains $name) {
        throw "El switch $name ya existe. Revisar antes de continuar."
    }
}

Write-Host "Verificaciones iniciales superadas." -ForegroundColor Green

# ─────────────────────────────────────────────────────────────
# 2. CREAR SWITCHES INTERNOS
# ─────────────────────────────────────────────────────────────

Write-Host "`n=== 2. Creando switches internos ===" -ForegroundColor Cyan

New-VMSwitch -Name $mgmtSwitch -SwitchType Internal

New-VMSwitch -Name $provSwitch -SwitchType Internal

# ─────────────────────────────────────────────────────────────
# 3. CONFIGURAR RED DE ADMINISTRACION
# ─────────────────────────────────────────────────────────────

Write-Host "`n=== 3. Configurando lab-mgmt ===" -ForegroundColor Cyan

$ifMgmt = Get-NetAdapter -Name "vEthernet ($mgmtSwitch)"

New-NetIPAddress `
    -IPAddress $mgmtIP `
    -PrefixLength $mgmtPrefix `
    -InterfaceIndex $ifMgmt.ifIndex

# Crear NAT para salida a Internet
New-NetNat `
    -Name $natName `
    -InternalIPInterfaceAddressPrefix $mgmtSubnet

Write-Host "lab-mgmt configurada: $mgmtIP/$mgmtPrefix" -ForegroundColor Green

# ─────────────────────────────────────────────────────────────
# 4. CONFIGURAR RED PROVIDER
# ─────────────────────────────────────────────────────────────

Write-Host "`n=== 4. Configurando lab-provider ===" -ForegroundColor Cyan

$ifProv = Get-NetAdapter -Name "vEthernet ($provSwitch)"

New-NetIPAddress `
    -IPAddress $provIP `
    -PrefixLength $provPrefix `
    -InterfaceIndex $ifProv.ifIndex

Write-Host "lab-provider configurada: $provIP/$provPrefix" -ForegroundColor Green

# ─────────────────────────────────────────────────────────────
# 5. VERIFICACION FINAL
# ─────────────────────────────────────────────────────────────

Write-Host "`n=== 5. Resumen de infraestructura ===" -ForegroundColor Cyan

Get-VMSwitch |
    Where-Object { $_.Name -in @($mgmtSwitch, $provSwitch) } |
    Format-Table Name, SwitchType

Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object {
        $_.InterfaceAlias -in @(
            "vEthernet ($mgmtSwitch)",
            "vEthernet ($provSwitch)"
        )
    } |
    Format-Table InterfaceAlias, IPAddress, PrefixLength

Get-NetNat |
    Format-Table Name, InternalIPInterfaceAddressPrefix

Write-Host "`nRedes de laboratorio creadas correctamente." -ForegroundColor Green
