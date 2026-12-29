# ─────────────────────────────────────────────────────────────
# Script:     02-crear-vms-lab.ps1
# Módulo:     M2-1 / M2-2 · Host Hyper-V (Fase E2a · Perfil A · OpenStack 2026.1)
# Impacto:    [DESTRUCTIVO-POTENCIAL] Crea (si no existen) conmutadores, red NAT,
#             VM Generación 2 y discos VHDX. Interactivo por defecto:
#             - Pregunta recursos a destinar (RAM estática, vCPU, Cinder, Swift opcional)
#               mostrando la capacidad disponible del host.
#             - Permite elegir 3 modos de disco de SO:
#               [1] Disco OS vacío nuevo (para instalador Ubuntu 24.04 ISO)
#               [2] Copiar y redimensionar una plantilla VHDX cloud-init (+ seed.iso opcional)
#               [3] Omitir el disco OS ahora para adjuntar/exponer el disco cloud-init después
#             - Por defecto simula ([S]); solo aplica tras confirmación explícita ('CREAR').
#             Guarda siempre un informe Markdown local-* en evidencias/2026.1/.
# Uso:        .\02-crear-vms-lab.ps1                                 (asistente interactivo)
#             .\02-crear-vms-lab.ps1 -WhatIf                         (simulación forzada)
#             .\02-crear-vms-lab.ps1 -NonInteractive -MemoryGB 16 -CpuCount 6 -OsDiskMode DeferCloudInit -WhatIf:$false
# Requisito:  Windows 10 u 11 (o Windows Server 2016/2022+) con Hyper-V;
#             PowerShell como administrador
# Plataforma: Genérica (Intel VT-x o AMD-V/SVM)
# Estado:     🟦 PROPUESTO — creación interactiva de VM Perfil A (2026.1)
# Ejecuta en: Host de laboratorio Windows · PowerShell como administrador
# Reversión:  Stop-VM / Remove-VM, Remove-NetNat, Remove-VMSwitch y borrado manual de los .vhdx
# ─────────────────────────────────────────────────────────────

[CmdletBinding()]
param(
    [string]$VmName = "lab-aio",
    [string]$VmPath = (Join-Path $env:PUBLIC "Documents\Hyper-V\Virtual Machines"),
    [int]$MemoryGB = 16,              # estimación recomendada Perfil A (mínimo Kolla 2026.1: 8 GB)
    [int]$CpuCount = 6,               # deja siempre núcleos libres para el host
    [ValidateSet("NewEmpty", "CloudInitTemplate", "DeferCloudInit")]
    [string]$OsDiskMode = "DeferCloudInit",
    [string]$CloudInitTemplateVhd = "",
    [string]$IsoPath = "",            # seed.iso (cloud-init) o ISO instalador Ubuntu 24.04
    [int]$OsDiskSizeGB = 100,         # tamaño de os.vhdx (nuevo o redimensionado desde plantilla)
    [int]$CinderDiskSizeGB = 50,      # disco fijo dedicado para VG LVM cinder-volumes
    [ValidateRange(0, 16)]
    [int]$SwiftDiskCount = 0,         # 0 por defecto (Kolla-Ansible 2026.1 retiró Swift; opcional)
    [int]$SwiftDiskSizeGB = 15,       # parámetro configurable (GB por disco VHDX si -SwiftDiskCount > 0)
    [string]$MgmtSwitchName = "lab-mgmt",
    [string]$ProviderSwitchName = "lab-provider",
    [string]$NatName = "lab-nat",
    [string]$MgmtSubnet = "172.16.10.0/24",
    [string]$MgmtHostIP = "172.16.10.1",
    [string]$ProviderHostIP = "172.16.30.1",
    [string]$OutputDir = "",
    [switch]$NoReport,
    [switch]$NonInteractive,
    [switch]$WhatIf = $true           # simulación por defecto en modo no interactivo o explícito
)

$ErrorActionPreference = "Stop"

$whatIfExplicit = $PSBoundParameters.ContainsKey("WhatIf")
$warnings = [System.Collections.Generic.List[string]]::new()
$actions = [System.Collections.Generic.List[string]]::new()
$report = [System.Collections.Generic.List[string]]::new()

# ─────────────────────────────────────────────────────────────
# FUNCIONES AUXILIARES (CONSOLA, PRIVACIDAD, PROMPTS Y MARKDOWN)
# ─────────────────────────────────────────────────────────────

function Write-Section {
    param([string]$Title)

    Write-Host "`n============================================================" -ForegroundColor DarkGray
    Write-Host " $Title" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor DarkGray
}

function Write-Check {
    param(
        [string]$Name,
        [bool]$Success,
        [string]$Detail
    )

    if ($Success) {
        Write-Host "[OK] $Name : $Detail" -ForegroundColor Green
    } else {
        Write-Host "[AVISO] $Name : $Detail" -ForegroundColor Yellow
    }
}

function Add-Report {
    param([string]$Text = "")
    $report.Add($Text)
}

function ConvertTo-MDCell {
    param($Value)

    if ($null -eq $Value) { return "No disponible" }
    if ($Value -is [bool]) { return [string]$Value }
    $text = [string]$Value
    if ([string]::IsNullOrWhiteSpace($text)) { return "No disponible" }
    return ($text -replace '\|', '\|' -replace "`r?`n", " ")
}

function Protect-PersonalPath {
    param([string]$PathValue)

    if ([string]::IsNullOrWhiteSpace($PathValue)) { return "No disponible" }
    $userProfile = $env:USERPROFILE
    if ($userProfile -and $PathValue.StartsWith($userProfile, [System.StringComparison]::OrdinalIgnoreCase)) {
        return ('C:\Users\[valor enmascarado por el script]' + $PathValue.Substring($userProfile.Length))
    }
    return $PathValue
}

function Get-CpuVendor {
    param($CpuObject)

    if ($null -eq $CpuObject) { return "Desconocido" }
    $info = "$($CpuObject.Manufacturer) $($CpuObject.Name)"
    if ($info -match "Intel") { return "Intel" }
    if ($info -match "AMD") { return "AMD" }
    return "Otro"
}

function New-RowList {
    return ,([System.Collections.Generic.List[object[]]]::new())
}

function Add-ReportTable {
    param(
        [string[]]$Headers,
        [System.Collections.Generic.List[object[]]]$Rows
    )

    $colCount = $Headers.Count
    Add-Report ("| " + ($Headers -join " | ") + " |")
    Add-Report ("| " + ((1..$colCount | ForEach-Object { "---" }) -join " | ") + " |")

    if ($null -eq $Rows -or $Rows.Count -eq 0) {
        Add-Report ("| " + ((1..$colCount | ForEach-Object { "Sin registros" }) -join " | ") + " |")
    } else {
        foreach ($row in $Rows) {
            $cells = [System.Collections.Generic.List[string]]::new()
            for ($i = 0; $i -lt $colCount; $i++) {
                if ($i -lt $row.Count) {
                    $cells.Add((ConvertTo-MDCell $row[$i]))
                } else {
                    $cells.Add("No disponible")
                }
            }
            Add-Report ("| " + ($cells -join " | ") + " |")
        }
    }

    Add-Report
}

function Read-IntWithDefault {
    param(
        [string]$Prompt,
        [int]$DefaultValue,
        [int]$MinValue = 0,
        [int]$MaxValue = 10000
    )

    while ($true) {
        $raw = Read-Host "$Prompt [$DefaultValue]"
        if ([string]::IsNullOrWhiteSpace($raw)) { return $DefaultValue }
        $parsed = 0
        if ([int]::TryParse($raw.Trim(), [ref]$parsed) -and $parsed -ge $MinValue -and $parsed -le $MaxValue) {
            return $parsed
        }
        Write-Host "  Valor invalido. Introduce un entero entre $MinValue y $MaxValue." -ForegroundColor Yellow
    }
}

function Read-StringWithDefault {
    param(
        [string]$Prompt,
        [string]$DefaultValue
    )

    $raw = Read-Host "$Prompt [$DefaultValue]"
    if ([string]::IsNullOrWhiteSpace($raw)) { return $DefaultValue }
    return $raw.Trim().Trim('"')
}

function Write-VmCreationReport {
    param(
        [string]$ReportPath,
        [string]$ReportDirectory,
        [string]$DateIso,
        [string]$CpuVendor,
        [string]$OsCaption,
        [string]$OsBuild,
        [string]$ModeLabel,
        [string]$OutcomeText,
        $VerifiedVm
    )

    if (-not (Test-Path -LiteralPath $ReportDirectory)) {
        New-Item -ItemType Directory -Path $ReportDirectory -Force | Out-Null
    }
    if (Test-Path -LiteralPath $ReportPath) {
        throw "El archivo de informe ya existe y no se sobrescribira: $ReportPath"
    }

    $cmdShown = "``.\scripts\hyperv\02-crear-vms-lab.ps1 -VmName $VmName -MemoryGB $MemoryGB -CpuCount $CpuCount -OsDiskMode $OsDiskMode``"

    Add-Report "# Evidencia: M2-1 · Creación de VM del laboratorio (``$VmName``)"
    Add-Report
    $meta = New-RowList
    $meta.Add(@("**Fecha**", $DateIso))
    $meta.Add(@("**Nodo / Entorno**", "Host de laboratorio ($CpuVendor) · nombre de equipo [valor enmascarado por el script]"))
    $meta.Add(@("**Módulo / Laboratorio**", "M2-1 · §A.5 Creación y configuración de la VM Perfil A"))
    $meta.Add(@("**Tipo de captura**", "En ejecución (``scripts/hyperv/02-crear-vms-lab.ps1``, $ModeLabel)"))
    $meta.Add(@("**Usuario / Privilegios**", "[valor enmascarado por el script] · PowerShell administrador"))
    $meta.Add(@("**Comando(s)**", $cmdShown))
    $meta.Add(@("**Versión relevante**", "$OsCaption (build $OsBuild) · OpenStack 2026.1 Gazpacho"))
    Add-ReportTable @("Campo", "Valor") $meta

    Add-Report "## 1. Resultado"
    Add-Report
    Add-Report $OutcomeText
    Add-Report

    $osModeDesc = switch ($OsDiskMode) {
        "NewEmpty"          { "Disco vacío nuevo (``os.vhdx``, $OsDiskSizeGB GB dinámico) para instalador ISO" }
        "CloudInitTemplate" { "Copia de plantilla cloud-init ($(Protect-PersonalPath $CloudInitTemplateVhd)) → ``os.vhdx`` ($OsDiskSizeGB GB)" }
        "DeferCloudInit"    { "Sin disco OS todavía (ranura libre para adjuntar/exponer disco cloud-init posteriormente)" }
    }

    Add-Report "## 2. Parámetros elegidos"
    Add-Report
    $pRows = New-RowList
    $pRows.Add(@("Nombre de VM", $VmName))
    $pRows.Add(@("Ruta base de VMs", (Protect-PersonalPath $VmPath)))
    $pRows.Add(@("Memoria RAM estática", "$MemoryGB GB"))
    $pRows.Add(@("vCPU", $CpuCount))
    $pRows.Add(@("Modo de disco SO", $osModeDesc))
    $pRows.Add(@("ISO adjunta (DVD)", $(if ([string]::IsNullOrWhiteSpace($IsoPath)) { "Ninguna" } else { Protect-PersonalPath $IsoPath })))
    $pRows.Add(@('Disco Cinder (`cinder.vhdx`)', "$CinderDiskSizeGB GB (fijo)"))
    $pRows.Add(@("Discos Swift opcionales", "$SwiftDiskCount disco(s) de $SwiftDiskSizeGB GB"))
    $pRows.Add(@("Switches / NAT", "$MgmtSwitchName ($MgmtSubnet, NAT $NatName) y $ProviderSwitchName (sin NAT)"))
    Add-ReportTable @("Parámetro", "Valor") $pRows

    Add-Report "## 3. Acciones realizadas o simuladas"
    Add-Report
    if ($actions.Count -gt 0) {
        foreach ($act in $actions) { Add-Report "- $act" }
        Add-Report
    } else {
        Add-Report "Sin acciones."
        Add-Report
    }

    if ($OsDiskMode -eq "DeferCloudInit") {
        Add-Report "## 4. Pasos posteriores para adjuntar/exponer el disco cloud-init"
        Add-Report
        Add-Report "Al haber dejado la ranura de disco de sistema libre, adjunta tu disco VHDX de Ubuntu 24.04 cloud-init (y opcionalmente ``seed.iso``) con la VM apagada:"
        Add-Report
        Add-Report '```powershell'
        Add-Report "# 1. (Opcional) Redimensionar tu copia VHDX cloud-init antes de adjuntarla"
        Add-Report "Resize-VHD -Path '<ruta-a-tu-os-cloudimg.vhdx>' -SizeBytes ${OsDiskSizeGB}GB"
        Add-Report "# 2. Adjuntar el disco OS y fijarlo como primer dispositivo de arranque UEFI"
        Add-Report "`$osDrive = Add-VMHardDiskDrive -VMName '$VmName' -Path '<ruta-a-tu-os-cloudimg.vhdx>' -Passthru"
        Add-Report "Set-VMFirmware -VMName '$VmName' -FirstBootDevice `$osDrive"
        Add-Report "# 3. (Opcional) Adjuntar seed.iso (CIDATA) para cloud-init"
        Add-Report "Add-VMDvdDrive -VMName '$VmName' -Path '<ruta-a-tu-seed.iso>'"
        Add-Report '```'
        Add-Report
    }

    if ($VerifiedVm) {
        Add-Report "## 5. Verificación posterior de la VM"
        Add-Report
        $vProc = Get-VMProcessor -VMName $VerifiedVm.Name -ErrorAction SilentlyContinue
        $vMem = Get-VMMemory -VMName $VerifiedVm.Name -ErrorAction SilentlyContinue
        $vNics = @(Get-VMNetworkAdapter -VMName $VerifiedVm.Name -ErrorAction SilentlyContinue)
        $vDisks = @(Get-VMHardDiskDrive -VMName $VerifiedVm.Name -ErrorAction SilentlyContinue)
        $vDvds = @(Get-VMDvdDrive -VMName $VerifiedVm.Name -ErrorAction SilentlyContinue)
        $vTimeSync = Get-VMIntegrationService -VMName $VerifiedVm.Name -ErrorAction SilentlyContinue |
            Where-Object { $_.Id -like "*2497F4DE-E9FA-4204-80E4-4B75C46419C0" }

        $nicsSummary = ($vNics | ForEach-Object { "$($_.SwitchName):$($_.MacAddressSpoofing)" }) -join ", "
        $disksSummary = ($vDisks | ForEach-Object { if ($_.Path) { Split-Path -Leaf $_.Path } else { "(sin archivo)" } }) -join ", "
        $dvdsSummary = ($vDvds | ForEach-Object { if ($_.Path) { Split-Path -Leaf $_.Path } else { "(vacía)" } }) -join ", "

        $vRows = New-RowList
        $vRows.Add(@("Nombre / Estado", "$($VerifiedVm.Name) / $($VerifiedVm.State)"))
        $vRows.Add(@("Generación / Versión", "Gen $($VerifiedVm.Generation) / v$($VerifiedVm.Version)"))
        $vRows.Add(@("RAM inicial / Dinámica", "$([math]::Round($vMem.Startup / 1GB, 2)) GB / Dynamic=$($vMem.DynamicMemoryEnabled)"))
        $vRows.Add(@("vCPU / Anidación", "$($vProc.Count) / ExposeVirtualizationExtensions=$($vProc.ExposeVirtualizationExtensions)"))
        $vRows.Add(@("NICs / MAC Spoofing", $nicsSummary))
        $vRows.Add(@("Discos adjuntos", "$($vDisks.Count) archivo(s): $disksSummary"))
        $vRows.Add(@("Unidades DVD / ISO", "$($vDvds.Count) unidad(es): $dvdsSummary"))
        $vRows.Add(@("Time Synchronization Hyper-V", $(if ($vTimeSync) { "Enabled=$($vTimeSync.Enabled)" } else { "No disponible" })))
        Add-ReportTable @("Propiedad", "Valor verificado") $vRows
    }

    Add-Report "## 6. Advertencias"
    Add-Report
    if ($warnings.Count -gt 0) {
        foreach ($w in $warnings) { Add-Report "- $w" }
        Add-Report
    } else {
        Add-Report "No se detectaron advertencias."
        Add-Report
    }

    Add-Report "## Interpretación"
    Add-Report
    Add-Report "Pendiente de completar por el autor."
    Add-Report
    Add-Report "---"
    Add-Report
    Add-Report '*Generado automáticamente por `02-crear-vms-lab.ps1`.*'

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($ReportPath, ($report -join "`n") + "`n", $utf8NoBom)

    Write-Host "`nInforme local generado (excluido por .gitignore):" -ForegroundColor Green
    Write-Host $ReportPath -ForegroundColor Cyan
    Write-Host "Revisa privacidad y completa la seccion Interpretacion antes de retirar el prefijo local-." -ForegroundColor Gray
}

# ─────────────────────────────────────────────────────────────
# 1. COMPROBACIONES PREVIAS Y CAPACIDAD DEL HOST
# ─────────────────────────────────────────────────────────────

Write-Section "1. COMPROBACIONES PREVIAS DEL HOST"

$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Ejecuta PowerShell como administrador para consultar o crear recursos de Hyper-V."
}

$os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
$osCaption = if ($os) { $os.Caption } else { "Windows" }
$osBuild = if ($os) { [string]$os.BuildNumber } else { "N/D" }
$computer = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
$hostRamGB = if ($computer -and $computer.TotalPhysicalMemory) { [math]::Round($computer.TotalPhysicalMemory / 1GB, 1) } else { 0 }
$cpus = @(Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue)
$cpu = if ($cpus.Count -gt 0) { $cpus[0] } else { $null }
$cpuVendor = Get-CpuVendor $cpu
$hostLogicalCpus = if ($cpu) { [int]$cpu.NumberOfLogicalProcessors } else { 0 }

Import-Module Hyper-V -ErrorAction Stop

Write-Host "Plataforma detectada : Host de laboratorio ($cpuVendor)" -ForegroundColor Cyan
Write-Host "RAM fisica del host  : $hostRamGB GB (deja siempre margen libre para Windows)" -ForegroundColor Cyan
Write-Host "Hilos logicos CPU    : $hostLogicalCpus (deja siempre nucleos libres para Windows)" -ForegroundColor Cyan

# ─────────────────────────────────────────────────────────────
# 2. ASISTENTE INTERACTIVO DE RECURSOS Y DISCO CLOUD-INIT
# ─────────────────────────────────────────────────────────────

if (-not $NonInteractive) {
    Write-Section "2. ASISTENTE DE RECURSOS PARA LA VM AIO (OPENSTACK 2026.1)"

    $VmName = Read-StringWithDefault "Nombre de la VM" $VmName
    $VmPath = Read-StringWithDefault "Ruta base donde guardar la VM y sus discos VHDX" $VmPath
    $MemoryGB = Read-IntWithDefault "Memoria RAM estatica en GB (minimo Kolla: 8; recomendado AIO: 16-20)" $MemoryGB 4 512
    $CpuCount = Read-IntWithDefault "Numero de vCPU (recomendado AIO: 6-8)" $CpuCount 2 128

    if ($MemoryGB -lt 8) {
        $msg = "RAM elegida ($MemoryGB GB) por debajo del minimo de la guia rapida de Kolla-Ansible 2026.1 (8 GB)."
        Write-Warning $msg
        $warnings.Add($msg)
    }
    if ($hostRamGB -gt 0 -and $MemoryGB -gt [math]::Floor($hostRamGB * 0.8)) {
        $msg = "RAM elegida ($MemoryGB GB) supera el 80 % de la RAM del host ($hostRamGB GB); considera dejar mas margen para Windows."
        Write-Warning $msg
        $warnings.Add($msg)
    }
    if ($hostLogicalCpus -gt 0 -and $CpuCount -ge $hostLogicalCpus) {
        $msg = "vCPU elegidas ($CpuCount) igualan o superan los hilos logicos del host ($hostLogicalCpus)."
        Write-Warning $msg
        $warnings.Add($msg)
    }

    Write-Host "`nOrigen del disco de sistema operativo (Ubuntu 24.04 LTS Noble):" -ForegroundColor Cyan
    Write-Host "  [1] Crear disco OS vacio nuevo (os.vhdx) para instalador Ubuntu Server ISO"
    Write-Host "  [2] Copiar una plantilla VHDX cloud-init existente (y redimensionar + seed.iso opcional)"
    Write-Host "  [3] No crear disco OS ahora (dejar ranura libre para adjuntar/exponer disco cloud-init despues) [defecto]"
    $diskChoice = Read-Host "Elige modo de disco OS [1/2/3] (Enter = 3)"
    switch ($diskChoice.Trim()) {
        "1" { $OsDiskMode = "NewEmpty" }
        "2" { $OsDiskMode = "CloudInitTemplate" }
        default { $OsDiskMode = "DeferCloudInit" }
    }

    if ($OsDiskMode -eq "NewEmpty") {
        $OsDiskSizeGB = Read-IntWithDefault "Tamano del disco OS vacio (os.vhdx) en GB" $OsDiskSizeGB 40 2048
        $isoInput = Read-Host "Ruta opcional a la ISO instaladora de Ubuntu 24.04 (Enter para omitir)"
        if (-not [string]::IsNullOrWhiteSpace($isoInput)) { $IsoPath = $isoInput.Trim().Trim('"') }
    } elseif ($OsDiskMode -eq "CloudInitTemplate") {
        $CloudInitTemplateVhd = Read-StringWithDefault "Ruta al archivo .vhdx base de plantilla cloud-init" $CloudInitTemplateVhd
        $OsDiskSizeGB = Read-IntWithDefault "Tamano final deseado para la copia os.vhdx en GB (redimensiona si es mayor)" $OsDiskSizeGB 40 2048
        $isoInput = Read-Host "Ruta opcional a tu seed.iso de cloud-init (Enter para adjuntar despues)"
        if (-not [string]::IsNullOrWhiteSpace($isoInput)) { $IsoPath = $isoInput.Trim().Trim('"') }
    } else {
        $OsDiskSizeGB = Read-IntWithDefault "Tamano de referencia en GB para los comandos sugeridos de Resize-VHD" $OsDiskSizeGB 40 2048
        $isoInput = Read-Host "Ruta opcional a seed.iso para dejarla adjunta en DVD (Enter para omitir)"
        if (-not [string]::IsNullOrWhiteSpace($isoInput)) { $IsoPath = $isoInput.Trim().Trim('"') }
    }

    $CinderDiskSizeGB = Read-IntWithDefault "Tamano del disco dedicado para Cinder LVM (cinder.vhdx, fijo) en GB" $CinderDiskSizeGB 10 2048
    $SwiftDiskCount = Read-IntWithDefault "Discos opcionales para Swift independiente (0 recomendado en Kolla 2026.1)" $SwiftDiskCount 0 16
    if ($SwiftDiskCount -gt 0) {
        $SwiftDiskSizeGB = Read-IntWithDefault "Tamano de cada disco opcional Swift en GB" $SwiftDiskSizeGB 5 500
    }
}

# Configurar ruta de informe ahora que $VmName es definitivo
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$reportDir = if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    Join-Path $projectRoot "evidencias\2026.1"
} else {
    $OutputDir
}
$dateIso = Get-Date -Format "yyyy-MM-dd"
$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$safeVmSlug = ($VmName -replace '[^a-zA-Z0-9_-]', '-').ToLower()
$reportFile = Join-Path $reportDir "local-${timestamp}_m2-1_creacion-vm-${safeVmSlug}_host-windows.md"

$memoryBytes = [int64]$MemoryGB * 1GB
$osDiskBytes = [int64]$OsDiskSizeGB * 1GB
$cinderDiskBytes = [int64]$CinderDiskSizeGB * 1GB
$swiftDiskBytes = [int64]$SwiftDiskSizeGB * 1GB
$vmDiskDir = Join-Path $VmPath $VmName

# Comprobar si la VM ya existe
$existingVm = Get-VM -Name $VmName -ErrorAction SilentlyContinue
if ($existingVm) {
    Write-Check "VM '$VmName'" $true "La VM ya existe en Hyper-V. No se recreara ni sobrescribira."
    $warnings.Add("La VM '$VmName' ya existía previamente; se conservaron sus recursos intactos.")
    $actions.Add("Se detectó la VM existente '$VmName' y el script finalizó sin crear ni modificar recursos.")
    if (-not $NoReport) {
        Write-VmCreationReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
            -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild `
            -ModeLabel "VM EXISTENTE / SIN MODIFICACIONES" `
            -OutcomeText "**La VM ``$VmName`` ya existe en Hyper-V.** Se registró su estado actual y el script finalizó sin modificarla." `
            -VerifiedVm $existingVm
    }
    return
}

# Validar rutas si se especificaron plantilla cloud-init o ISO
if ($OsDiskMode -eq "CloudInitTemplate") {
    if ([string]::IsNullOrWhiteSpace($CloudInitTemplateVhd) -or -not (Test-Path -LiteralPath $CloudInitTemplateVhd)) {
        throw "No se encontro la plantilla VHDX cloud-init indicada: '$CloudInitTemplateVhd'."
    }
}
if (-not [string]::IsNullOrWhiteSpace($IsoPath) -and -not (Test-Path -LiteralPath $IsoPath)) {
    throw "No se encontro el archivo ISO indicado: '$IsoPath'."
}

# Comprobar conflicto NetNat (Microsoft limita a 1 NetNat por host)
$existingNats = @(Get-NetNat -ErrorAction SilentlyContinue)
$otherNats = @($existingNats | Where-Object { $_.Name -ne $NatName })
if ($otherNats.Count -gt 0) {
    $msg = "Ya existe otra red NetNat ajena a '$NatName'. Windows solo admite una red NAT interna por host."
    Write-Warning $msg
    $warnings.Add($msg)
}

# ─────────────────────────────────────────────────────────────
# 3. CONFIRMACION INTERACTIVA ANTES DE APLICAR CAMBIOS
# ─────────────────────────────────────────────────────────────

$applyChanges = $false
if ($NonInteractive) {
    $applyChanges = (-not $WhatIf)
} elseif ($whatIfExplicit) {
    $applyChanges = (-not $WhatIf)
} else {
    Write-Section "3. RESUMEN Y CONFIRMACION"
    Write-Host "VM               : $VmName (Gen 2, Secure Boot Off, anidacion ON, MAC spoofing ON, sin Time Sync)"
    Write-Host "Ruta             : $(Protect-PersonalPath $VmPath)"
    Write-Host "Recursos         : $MemoryGB GB RAM estatica · $CpuCount vCPU"
    Write-Host "Modo disco OS    : $OsDiskMode $(if ($OsDiskMode -ne 'DeferCloudInit') { "($OsDiskSizeGB GB)" } else { '(adjuntar despues)' })"
    Write-Host "Disco Cinder LVM : $CinderDiskSizeGB GB (fijo)"
    Write-Host "Discos Swift     : $SwiftDiskCount"
    if (-not [string]::IsNullOrWhiteSpace($IsoPath)) {
        Write-Host "ISO DVD          : $(Protect-PersonalPath $IsoPath)"
    }
    Write-Host "`n  [S] Simular sin crear nada (por defecto)" -ForegroundColor Yellow
    Write-Host "  [A] Aplicar y crear la VM ahora (requiere confirmacion escrita)" -ForegroundColor Green
    Write-Host "  [C] Cancelar" -ForegroundColor Gray
    $runChoice = Read-Host "Elige una opcion [S/A/C] (Enter = S)"
    if ($runChoice -match '^(c|C)$') {
        Write-Host "Operacion cancelada por el autor." -ForegroundColor Gray
        return
    } elseif ($runChoice -match '^(a|A)$') {
        $typed = Read-Host "Escribe 'CREAR' para confirmar la creacion de la VM y sus discos VHDX"
        if ($typed -eq "CREAR") {
            $applyChanges = $true
        } else {
            Write-Host "Confirmacion no recibida; se ejecuta en modo simulacion sin cambios." -ForegroundColor Yellow
            $applyChanges = $false
        }
    }
}

if ($applyChanges -and $otherNats.Count -gt 0) {
    $actions.Add("Creación abortada por conflicto con una red NetNat preexistente.")
    if (-not $NoReport) {
        Write-VmCreationReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
            -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild `
            -ModeLabel "ABORTADO POR CONFLICTO NETNAT" `
            -OutcomeText '**Abortado:** existe otra red `NetNat` en el host y Windows solo admite una red NAT interna.' `
            -VerifiedVm $null
    }
    throw "Abortado para evitar conflicto con una red NetNat preexistente."
}

# ─────────────────────────────────────────────────────────────
# 4. REDES (REUTILIZA EXISTENTES O CREA SI FALTAN)
# ─────────────────────────────────────────────────────────────

Write-Section "4. CONMUTADORES VIRTUALES Y RED NAT"

$mgmtExists = [bool](Get-VMSwitch -Name $MgmtSwitchName -ErrorAction SilentlyContinue)
$provExists = [bool](Get-VMSwitch -Name $ProviderSwitchName -ErrorAction SilentlyContinue)
$natExists = [bool](Get-NetNat -Name $NatName -ErrorAction SilentlyContinue)

if ($mgmtExists) {
    Write-Check $MgmtSwitchName $true "Ya existe; se reutiliza."
    $actions.Add("Switch '$MgmtSwitchName' ya existente: reutilizado.")
} elseif (-not $applyChanges) {
    $actions.Add("[SIMULACIÓN] Se crearía switch interno '$MgmtSwitchName' con IP '$MgmtHostIP/24'.")
} else {
    New-VMSwitch -Name $MgmtSwitchName -SwitchType Internal | Out-Null
    $actions.Add("Switch interno '$MgmtSwitchName' creado.")
}

if ($provExists) {
    Write-Check $ProviderSwitchName $true "Ya existe; se reutiliza."
    $actions.Add("Switch '$ProviderSwitchName' ya existente: reutilizado.")
} elseif (-not $applyChanges) {
    $actions.Add("[SIMULACIÓN] Se crearía switch interno '$ProviderSwitchName' con IP '$ProviderHostIP/24' (sin NAT).")
} else {
    New-VMSwitch -Name $ProviderSwitchName -SwitchType Internal | Out-Null
    $actions.Add("Switch interno '$ProviderSwitchName' creado.")
}

if ($applyChanges) {
    $ifMgmt = (Get-NetAdapter -Name "vEthernet ($MgmtSwitchName)").ifIndex
    if (-not (Get-NetIPAddress -InterfaceIndex $ifMgmt -IPAddress $MgmtHostIP -ErrorAction SilentlyContinue)) {
        New-NetIPAddress -IPAddress $MgmtHostIP -PrefixLength 24 -InterfaceIndex $ifMgmt | Out-Null
        $actions.Add("IP '$MgmtHostIP/24' asignada a 'vEthernet ($MgmtSwitchName)'.")
    }
    if (-not $natExists) {
        New-NetNat -Name $NatName -InternalIPInterfaceAddressPrefix $MgmtSubnet | Out-Null
        $actions.Add("Red NAT '$NatName' ($MgmtSubnet) creada.")
    } else {
        Write-Check $NatName $true "Red NAT ya existente; se reutiliza."
        $actions.Add("Red NAT '$NatName' ya existente: reutilizada.")
    }

    $ifProv = (Get-NetAdapter -Name "vEthernet ($ProviderSwitchName)").ifIndex
    if (-not (Get-NetIPAddress -InterfaceIndex $ifProv -IPAddress $ProviderHostIP -ErrorAction SilentlyContinue)) {
        New-NetIPAddress -IPAddress $ProviderHostIP -PrefixLength 24 -InterfaceIndex $ifProv | Out-Null
        $actions.Add("IP '$ProviderHostIP/24' asignada a 'vEthernet ($ProviderSwitchName)' (sin NAT).")
    }
} elseif (-not $natExists) {
    $actions.Add("[SIMULACIÓN] Se crearía red NAT '$NatName' ($MgmtSubnet).")
}

# ─────────────────────────────────────────────────────────────
# 5. CREACION DE VM Y DISCOS VHDX (O SIMULACION)
# ─────────────────────────────────────────────────────────────

Write-Section "5. MAQUINA VIRTUAL '$VmName' Y DISCOS VHDX"

$osVhd = Join-Path $vmDiskDir "os.vhdx"
$cinderVhd = Join-Path $vmDiskDir "cinder.vhdx"

if (-not $applyChanges) {
    $actions.Add("[SIMULACIÓN] Se crearía VM '$VmName' Gen 2 (Secure Boot Off, $MemoryGB GB RAM estática, $CpuCount vCPU, ExposeVirtualizationExtensions=True, MAC Spoofing On, Time Sync desactivado).")
    if ($OsDiskMode -eq "NewEmpty") {
        $actions.Add("[SIMULACIÓN] Se crearía disco OS vacío '$(Protect-PersonalPath $osVhd)' ($OsDiskSizeGB GB dinámico).")
    } elseif ($OsDiskMode -eq "CloudInitTemplate") {
        $actions.Add("[SIMULACIÓN] Se copiaría plantilla cloud-init '$(Protect-PersonalPath $CloudInitTemplateVhd)' a '$(Protect-PersonalPath $osVhd)' y se redimensionaría a $OsDiskSizeGB GB si procede.")
    } else {
        $actions.Add("[SIMULACIÓN] Se omitiría la creación de os.vhdx para adjuntar/exponer el disco cloud-init posteriormente.")
    }
    if (-not [string]::IsNullOrWhiteSpace($IsoPath)) {
        $actions.Add("[SIMULACIÓN] Se adjuntaría la unidad DVD con '$(Protect-PersonalPath $IsoPath)'.")
    }
    $actions.Add("[SIMULACIÓN] Se crearía disco Cinder '$(Protect-PersonalPath $cinderVhd)' ($CinderDiskSizeGB GB fijo) y $SwiftDiskCount disco(s) Swift opcional(es).")

    foreach ($a in $actions) { Write-Host " - $a" -ForegroundColor Yellow }

    if (-not $NoReport) {
        Write-VmCreationReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
            -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild `
            -ModeLabel "SIMULACIÓN / SIN MODIFICACIONES" `
            -OutcomeText '**Modo simulación (sin modificaciones):** no se creó ningún recurso en el host. Vuelve a ejecutar eligiendo `[A]` y escribiendo `CREAR` cuando confirmes los parámetros.' `
            -VerifiedVm $null
    }
    return
}

New-VM -Name $VmName -Generation 2 -Path $VmPath -MemoryStartupBytes $memoryBytes -SwitchName $MgmtSwitchName | Out-Null
Set-VMFirmware -VMName $VmName -EnableSecureBoot Off
Set-VMMemory -VMName $VmName -StartupBytes $memoryBytes -DynamicMemoryEnabled $false
Set-VMProcessor -VMName $VmName -Count $CpuCount -ExposeVirtualizationExtensions $true

Add-VMNetworkAdapter -VMName $VmName -SwitchName $ProviderSwitchName | Out-Null
Set-VMNetworkAdapter -VMName $VmName -MacAddressSpoofing On

Get-VMIntegrationService -VMName $VmName |
    Where-Object { $_.Id -like "*2497F4DE-E9FA-4204-80E4-4B75C46419C0" } |
    Disable-VMIntegrationService

$actions.Add("VM '$VmName' Gen 2 creada (Secure Boot Off, $MemoryGB GB RAM estática, $CpuCount vCPU, anidación activa, MAC Spoofing On, Time Sync desactivado).")

if (-not (Test-Path -LiteralPath $vmDiskDir)) {
    New-Item -ItemType Directory -Path $vmDiskDir -Force | Out-Null
}

$osDrive = $null
if ($OsDiskMode -eq "NewEmpty") {
    New-VHD -Path $osVhd -SizeBytes $osDiskBytes -Dynamic | Out-Null
    $osDrive = Add-VMHardDiskDrive -VMName $VmName -Path $osVhd -Passthru
    $actions.Add("Disco OS vacío creado y adjuntado: os.vhdx ($OsDiskSizeGB GB dinámico).")
} elseif ($OsDiskMode -eq "CloudInitTemplate") {
    Copy-Item -LiteralPath $CloudInitTemplateVhd -Destination $osVhd -Force
    $vhdInfo = Get-VHD -Path $osVhd
    if ($osDiskBytes -gt $vhdInfo.Size) {
        Resize-VHD -Path $osVhd -SizeBytes $osDiskBytes
        $actions.Add("Plantilla cloud-init copiada a os.vhdx y redimensionada de $([math]::Round($vhdInfo.Size / 1GB, 2)) GB a $OsDiskSizeGB GB.")
    } else {
        $actions.Add("Plantilla cloud-init copiada a os.vhdx conservando su tamaño original ($([math]::Round($vhdInfo.Size / 1GB, 2)) GB).")
    }
    $osDrive = Add-VMHardDiskDrive -VMName $VmName -Path $osVhd -Passthru
} else {
    $actions.Add("Disco OS omitido por elección del autor (ranura libre para adjuntar/exponer disco cloud-init posteriormente).")
}

New-VHD -Path $cinderVhd -SizeBytes $cinderDiskBytes -Fixed | Out-Null
Add-VMHardDiskDrive -VMName $VmName -Path $cinderVhd
$actions.Add("Disco Cinder creado y adjuntado: cinder.vhdx ($CinderDiskSizeGB GB fijo).")

for ($i = 0; $i -lt $SwiftDiskCount; $i++) {
    $swiftVhd = Join-Path $vmDiskDir "swift-d${i}.vhdx"
    New-VHD -Path $swiftVhd -SizeBytes $swiftDiskBytes -Dynamic | Out-Null
    Add-VMHardDiskDrive -VMName $VmName -Path $swiftVhd
    $actions.Add("Disco Swift opcional creado y adjuntado: swift-d${i}.vhdx ($SwiftDiskSizeGB GB dinámico).")
}

$dvdDrive = $null
if (-not [string]::IsNullOrWhiteSpace($IsoPath)) {
    $dvdDrive = Add-VMDvdDrive -VMName $VmName -Path $IsoPath -Passthru
    $actions.Add("ISO adjunta en DVD virtual: $(Split-Path -Leaf $IsoPath).")
}

# Orden de arranque UEFI coherente con el modo elegido
if ($OsDiskMode -eq "CloudInitTemplate" -and $osDrive) {
    Set-VMFirmware -VMName $VmName -FirstBootDevice $osDrive
    $actions.Add("Primer dispositivo de arranque UEFI fijado en os.vhdx (seed.iso queda como volumen CIDATA).")
} elseif ($OsDiskMode -eq "NewEmpty" -and $dvdDrive) {
    Set-VMFirmware -VMName $VmName -FirstBootDevice $dvdDrive
    $actions.Add("Primer dispositivo de arranque UEFI fijado en la ISO instaladora.")
}

# ─────────────────────────────────────────────────────────────
# 6. VERIFICACION FINAL E INFORME
# ─────────────────────────────────────────────────────────────

Write-Section "6. RESUMEN DE VERIFICACION"

$createdVm = Get-VM -Name $VmName
$createdVm | Select-Object Name, Generation, Version, State | Format-Table -AutoSize | Out-Host
Get-VMHardDiskDrive -VMName $VmName |
    Select-Object ControllerType, ControllerNumber, ControllerLocation, @{ Name = 'Archivo'; Expression = { Split-Path -Leaf $_.Path } } |
    Format-Table -AutoSize | Out-Host
Get-VMNetworkAdapter -VMName $VmName |
    Select-Object Name, SwitchName, MacAddressSpoofing |
    Format-Table -AutoSize | Out-Host

if ($OsDiskMode -eq "DeferCloudInit") {
    Write-Host "`nComandos para adjuntar tu disco cloud-init y seed.iso posteriormente (VM apagada):" -ForegroundColor Cyan
    Write-Host "  Resize-VHD -Path '<ruta-os-cloudimg.vhdx>' -SizeBytes ${OsDiskSizeGB}GB" -ForegroundColor Gray
    Write-Host "  `$osDrive = Add-VMHardDiskDrive -VMName '$VmName' -Path '<ruta-os-cloudimg.vhdx>' -Passthru" -ForegroundColor Gray
    Write-Host "  Set-VMFirmware -VMName '$VmName' -FirstBootDevice `$osDrive" -ForegroundColor Gray
    Write-Host "  Add-VMDvdDrive -VMName '$VmName' -Path '<ruta-seed.iso>'" -ForegroundColor Gray
}

if (-not $NoReport) {
    Write-VmCreationReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
        -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild `
        -ModeLabel "EJECUCIÓN REAL CONFIRMADA" `
        -OutcomeText "**VM ``$VmName`` creada y verificada correctamente** para OpenStack 2026.1 Gazpacho ($MemoryGB GB RAM estática, $CpuCount vCPU, modo disco OS: ``$OsDiskMode``, Cinder $CinderDiskSizeGB GB)." `
        -VerifiedVm $createdVm
}

Write-Host "`nDefinicion de la VM '$VmName' completada correctamente." -ForegroundColor Green
