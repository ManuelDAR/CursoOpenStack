# ─────────────────────────────────────────────────────────────
# Script:     03-inventario-vm.ps1
# Módulo:     M2-1 · Host Hyper-V (Fase E2a · OpenStack 2026.1 Gazpacho)
# Impacto:    [READ-ONLY] Solo lectura; no modifica la VM ni el host.
#             Interactivo por defecto: si omites -VMName lista las VMs disponibles
#             para elegir una por número o nombre.
#             Genera informe Markdown con prefijo local- en evidencias/2026.1/
#             (excluido por .gitignore) y nunca sobrescribe un archivo existente.
# Uso:        .\03-inventario-vm.ps1
#             .\03-inventario-vm.ps1 -VMName "lab-aio"
#             .\03-inventario-vm.ps1 -VMName "lab-aio" -NoReport
#             .\03-inventario-vm.ps1 -VMName "lab-aio" -NonInteractive
# Requisito:  Windows 10 u 11 (o Windows Server 2016/2022+) con Hyper-V;
#             PowerShell como administrador
# Plataforma: Genérica (Intel VT-x o AMD-V/SVM)
# Estado:     🟦 PROPUESTO — inventario interactivo de solo lectura (2026.1)
# Ejecuta en: Host de laboratorio Windows · PowerShell como administrador
# ─────────────────────────────────────────────────────────────

[CmdletBinding()]
param(
    [string]$VMName = "",
    [string]$OutputDir = "",
    [switch]$NoReport,
    [switch]$NonInteractive
)

$ErrorActionPreference = "Stop"

$report = [System.Collections.Generic.List[string]]::new()

# ─────────────────────────────────────────────────────────────
# FUNCIONES AUXILIARES (CONSOLA, PRIVACIDAD Y MARKDOWN)
# ─────────────────────────────────────────────────────────────

function Write-Section {
    param([string]$Title)

    Write-Host "`n============================================================" -ForegroundColor DarkGray
    Write-Host " $Title" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor DarkGray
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

function Format-Bytes {
    param([long]$Bytes)

    if ($Bytes -ge 1TB) { return "{0:N2} TB" -f ($Bytes / 1TB) }
    if ($Bytes -ge 1GB) { return "{0:N2} GB" -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return "{0:N2} MB" -f ($Bytes / 1MB) }
    return "$Bytes bytes"
}

# ─────────────────────────────────────────────────────────────
# 1. VALIDACIONES Y SELECCION INTERACTIVA DE VM
# ─────────────────────────────────────────────────────────────

Write-Section "1. INVENTARIO DE MAQUINA VIRTUAL"

$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Ejecuta PowerShell como administrador para consultar el inventario de Hyper-V."
}

Import-Module Hyper-V -ErrorAction Stop

if ([string]::IsNullOrWhiteSpace($VMName)) {
    if ($NonInteractive) {
        throw "En modo -NonInteractive debes indicar -VMName."
    }
    $allVms = @(Get-VM -ErrorAction SilentlyContinue)
    if ($allVms.Count -eq 0) {
        throw "No existen maquinas virtuales registradas en Hyper-V."
    }
    Write-Host "Maquinas virtuales disponibles en Hyper-V:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $allVms.Count; $i++) {
        Write-Host ("  [{0}] {1} (Gen {2}, {3})" -f ($i + 1), $allVms[$i].Name, $allVms[$i].Generation, $allVms[$i].State)
    }
    $sel = Read-Host "Elige numero o escribe el nombre de la VM [1]"
    if ([string]::IsNullOrWhiteSpace($sel)) {
        $VMName = $allVms[0].Name
    } else {
        $idx = 0
        if ([int]::TryParse($sel.Trim(), [ref]$idx) -and $idx -ge 1 -and $idx -le $allVms.Count) {
            $VMName = $allVms[$idx - 1].Name
        } else {
            $VMName = $sel.Trim()
        }
    }
}

try {
    $vm = Get-VM -Name $VMName -ErrorAction Stop
} catch {
    throw "No se encontro la VM '$VMName'. Verifica el nombre con Get-VM."
}

$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$reportDir = if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    Join-Path $projectRoot "evidencias\2026.1"
} else {
    $OutputDir
}

$dateIso = Get-Date -Format "yyyy-MM-dd"
$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$safeVmSlug = ($vm.Name -replace '[^a-zA-Z0-9_-]', '-').ToLower()
$reportFile = Join-Path $reportDir "local-${timestamp}_m2-1_inventario-vm-${safeVmSlug}_host-windows.md"

Write-Host "VM seleccionada: $($vm.Name)" -ForegroundColor Green

# ─────────────────────────────────────────────────────────────
# 2. RECOPILACION DE DATOS Y SALIDA EN CONSOLA
# ─────────────────────────────────────────────────────────────

$os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
$osCaption = if ($os) { $os.Caption } else { "Windows" }
$osBuild = if ($os) { [string]$os.BuildNumber } else { "N/D" }
$cpus = @(Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue)
$cpuVendor = Get-CpuVendor $(if ($cpus.Count -gt 0) { $cpus[0] } else { $null })

$memory = Get-VMMemory -VMName $vm.Name
$processor = Get-VMProcessor -VMName $vm.Name
$networkAdapters = @(Get-VMNetworkAdapter -VMName $vm.Name)
$hardDisks = @(Get-VMHardDiskDrive -VMName $vm.Name)
$dvdDrives = @(Get-VMDvdDrive -VMName $vm.Name)
$integrationServices = @(Get-VMIntegrationService -VMName $vm.Name)
$snapshots = @(Get-VMSnapshot -VMName $vm.Name)
$firmware = if ($vm.Generation -eq 2) { Get-VMFirmware -VMName $vm.Name } else { $null }

Write-Section "2. IDENTIFICACION, MEMORIA Y PROCESADOR"
[PSCustomObject]@{
    Nombre                         = $vm.Name
    Estado                         = $vm.State
    Generacion                     = $vm.Generation
    VersionConfiguracion           = $vm.Version
    MemoriaInicio                  = Format-Bytes $memory.Startup
    MemoriaDinamica                = $memory.DynamicMemoryEnabled
    vCPU                           = $processor.Count
    ExposeVirtualizationExtensions = $processor.ExposeVirtualizationExtensions
    Checkpoints                    = $snapshots.Count
} | Format-List | Out-Host

Write-Section "3. DISCOS VIRTUALES Y ADAPTADORES DE RED"
$hardDisks | Select-Object ControllerType, ControllerNumber, ControllerLocation, @{ Name = 'Ruta'; Expression = { Protect-PersonalPath $_.Path } } |
    Format-Table -AutoSize | Out-Host
$networkAdapters | Select-Object Name, SwitchName, Status, MacAddressSpoofing, DynamicMacAddressEnabled |
    Format-Table -AutoSize | Out-Host

Write-Section "4. SERVICIOS DE INTEGRACION Y CHECKPOINTS"
$integrationServices | Select-Object Name, Enabled, PrimaryStatusDescription | Format-Table -AutoSize | Out-Host
if ($snapshots.Count -gt 0) {
    $snapshots | Select-Object Name, SnapshotType, CreationTime, State | Format-Table -AutoSize | Out-Host
} else {
    Write-Host "No existen puntos de control registrados para esta VM." -ForegroundColor Gray
}

# ─────────────────────────────────────────────────────────────
# 3. CONSTRUCCION Y GUARDADO DEL INFORME MARKDOWN
# ─────────────────────────────────────────────────────────────

if (-not $NoReport) {
    if (-not (Test-Path -LiteralPath $reportDir)) {
        New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
    }
    if (Test-Path -LiteralPath $reportFile) {
        throw "El archivo de informe ya existe y no se sobrescribira: $reportFile"
    }

    Add-Report "# Evidencia: M2-1 · Inventario técnico de VM (``$($vm.Name)``)"
    Add-Report
    $meta = New-RowList
    $meta.Add(@("**Fecha**", $dateIso))
    $meta.Add(@("**Nodo / Entorno**", "Host de laboratorio ($cpuVendor) · nombre de equipo [valor enmascarado por el script] · VM ``$($vm.Name)``"))
    $meta.Add(@("**Módulo / Laboratorio**", "M2-1 · §A.5 Inventario de la VM Hyper-V"))
    $meta.Add(@("**Tipo de captura**", 'En ejecución (`scripts/hyperv/03-inventario-vm.ps1`, SOLO LECTURA)'))
    $meta.Add(@("**Usuario / Privilegios**", "[valor enmascarado por el script] · PowerShell administrador"))
    $meta.Add(@("**Comando(s)**", "``.\scripts\hyperv\03-inventario-vm.ps1 -VMName $($vm.Name)``"))
    $meta.Add(@("**Versión relevante**", "$osCaption (build $osBuild) · OpenStack 2026.1 Gazpacho"))
    Add-ReportTable @("Campo", "Valor") $meta

    Add-Report "## 1. Identificación general"
    Add-Report
    $r1 = New-RowList
    $r1.Add(@("Nombre", $vm.Name))
    $r1.Add(@("Estado", $vm.State))
    $r1.Add(@("Generación", $vm.Generation))
    $r1.Add(@("Versión de configuración", $vm.Version))
    $r1.Add(@("Ruta de configuración", (Protect-PersonalPath $vm.ConfigurationLocation)))
    $r1.Add(@("Ruta de checkpoints", (Protect-PersonalPath $vm.CheckpointFileLocation)))
    $r1.Add(@("Sistema operativo del host", $osCaption))
    $r1.Add(@("Build del host", $osBuild))
    Add-ReportTable @("Propiedad", "Valor") $r1

    Add-Report "## 2. Memoria RAM"
    Add-Report
    $r2 = New-RowList
    $r2.Add(@("Memoria de inicio", (Format-Bytes $memory.Startup)))
    $r2.Add(@("Memoria dinámica habilitada", $memory.DynamicMemoryEnabled))
    $r2.Add(@("Memoria mínima", (Format-Bytes $memory.Minimum)))
    $r2.Add(@("Memoria máxima", (Format-Bytes $memory.Maximum)))
    $r2.Add(@("Buffer de memoria", "$($memory.Buffer)%"))
    $r2.Add(@("Prioridad de memoria", $memory.Priority))
    Add-ReportTable @("Propiedad", "Valor") $r2

    Add-Report "## 3. Procesador virtual"
    Add-Report
    $r3 = New-RowList
    $r3.Add(@("Procesadores virtuales", $processor.Count))
    $r3.Add(@("Virtualización anidada", $processor.ExposeVirtualizationExtensions))
    $r3.Add(@("Compatibilidad de migración", $processor.CompatibilityForMigrationEnabled))
    $r3.Add(@("Compatibilidad con SO antiguos", $processor.CompatibilityForOlderOperatingSystemsEnabled))
    $r3.Add(@("Límite de CPU", "$($processor.Maximum)%"))
    $r3.Add(@("Reserva de CPU", "$($processor.Reserve)%"))
    $r3.Add(@("Peso relativo", $processor.RelativeWeight))
    Add-ReportTable @("Propiedad", "Valor") $r3

    Add-Report "## 4. Discos virtuales adjuntos"
    Add-Report
    $diskRows = New-RowList
    foreach ($disk in $hardDisks) {
        $format = "No disponible"
        $type = "No disponible"
        $virtualSize = "No disponible"
        $fileSize = "No disponible"
        try {
            $vhd = Get-VHD -Path $disk.Path -ErrorAction Stop
            $format = $vhd.VhdFormat
            $type = $vhd.VhdType
            $virtualSize = Format-Bytes $vhd.Size
            $fileSize = Format-Bytes $vhd.FileSize
        } catch {
            # Sin acceso al archivo VHDX o ruta desmontada
        }
        $diskRows.Add(@(
            $disk.ControllerType,
            $disk.ControllerNumber,
            $disk.ControllerLocation,
            (Protect-PersonalPath $disk.Path),
            $format,
            $type,
            $virtualSize,
            $fileSize
        ))
    }
    Add-ReportTable @("Controlador", "Número", "Ubicación", "Ruta", "Formato", "Tipo", "Capacidad virtual", "Tamaño archivo") $diskRows

    Add-Report "## 5. Unidades ópticas"
    Add-Report
    $dvdRows = New-RowList
    foreach ($dvd in $dvdDrives) {
        $dvdRows.Add(@(
            $dvd.ControllerType,
            $dvd.ControllerNumber,
            $dvd.ControllerLocation,
            (Protect-PersonalPath $dvd.Path)
        ))
    }
    Add-ReportTable @("Controlador", "Número", "Ubicación", "ISO adjunta") $dvdRows

    Add-Report "## 6. Adaptadores de red"
    Add-Report
    $netRows = New-RowList
    foreach ($adapter in $networkAdapters) {
        $vlanMode = "No configurado"
        $vlanId = "No configurado"
        if ($adapter.VlanSetting) {
            $vlanMode = $adapter.VlanSetting.OperationMode
            $vlanId = if ($vlanMode -eq "Trunk") {
                $adapter.VlanSetting.AllowedVlanIdList
            } else {
                $adapter.VlanSetting.AccessVlanId
            }
        }
        $netRows.Add(@(
            $adapter.Name,
            $adapter.SwitchName,
            ($adapter.Status -join ", "),
            "[valor enmascarado por el script]",
            $adapter.DynamicMacAddressEnabled,
            $adapter.MacAddressSpoofing,
            $vlanMode,
            $vlanId,
            ($adapter.IPAddresses -join ", ")
        ))
    }
    Add-ReportTable @("Adaptador", "Switch virtual", "Estado", "Dirección MAC", "MAC dinámica", "MAC Spoofing", "Modo VLAN", "VLAN ID", "Direcciones IP reportadas") $netRows

    Add-Report "## 7. Firmware y seguridad"
    Add-Report
    if ($firmware) {
        $bootOrder = @($firmware.BootOrder | ForEach-Object { $_.BootType }) -join ", "
        $r7 = New-RowList
        $r7.Add(@("Tipo de firmware", "UEFI"))
        $r7.Add(@("Secure Boot", $firmware.SecureBoot))
        $r7.Add(@("Plantilla Secure Boot", $firmware.SecureBootTemplate))
        $r7.Add(@("Orden de arranque", $bootOrder))
        Add-ReportTable @("Propiedad", "Valor") $r7
    } else {
        Add-Report "VM de generación 1: utiliza BIOS virtual tradicional."
        Add-Report
    }

    Add-Report "## 8. Servicios de integración Hyper-V"
    Add-Report
    $intRows = New-RowList
    foreach ($service in $integrationServices) {
        $intRows.Add(@(
            $service.Name,
            $service.Enabled,
            $service.PrimaryStatusDescription,
            $service.SecondaryStatusDescription
        ))
    }
    Add-ReportTable @("Servicio", "Habilitado", "Estado principal", "Estado secundario") $intRows

    Add-Report "## 9. Configuración y puntos de control (Checkpoints)"
    Add-Report
    $cpCfgRows = New-RowList
    $cpCfgRows.Add(@("Tipo de checkpoint", $vm.CheckpointType))
    $cpCfgRows.Add(@("Checkpoint habilitado", ($vm.CheckpointType -ne "Disabled")))
    $cpCfgRows.Add(@("Ruta de checkpoints", (Protect-PersonalPath $vm.SnapshotFileLocation)))
    Add-ReportTable @("Propiedad", "Valor") $cpCfgRows

    Add-Report "### 9.1 Puntos de control existentes"
    Add-Report
    $snapRows = New-RowList
    foreach ($snap in $snapshots) {
        $snapRows.Add(@(
            $snap.Name,
            $snap.Id,
            $snap.CreationTime,
            $snap.SnapshotType,
            $snap.State
        ))
    }
    Add-ReportTable @("Nombre", "ID", "Fecha de creación", "Tipo", "Estado") $snapRows

    Add-Report "## 10. Configuración adicional"
    Add-Report
    $r10 = New-RowList
    $r10.Add(@("Acción de inicio automático", $vm.AutomaticStartAction))
    $r10.Add(@("Retraso de inicio", $vm.AutomaticStartDelay))
    $r10.Add(@("Acción de apagado automático", $vm.AutomaticStopAction))
    $r10.Add(@("Ruta de Smart Paging", (Protect-PersonalPath $vm.SmartPagingFilePath)))
    Add-ReportTable @("Propiedad", "Valor") $r10

    Add-Report "## 11. Resumen de recursos"
    Add-Report
    $r11 = New-RowList
    $r11.Add(@("Procesadores virtuales", $processor.Count))
    $r11.Add(@("Memoria inicial", (Format-Bytes $memory.Startup)))
    $r11.Add(@("Discos virtuales", $hardDisks.Count))
    $r11.Add(@("Unidades ópticas", $dvdDrives.Count))
    $r11.Add(@("Adaptadores de red", $networkAdapters.Count))
    $r11.Add(@("Virtualización anidada", $processor.ExposeVirtualizationExtensions))
    $r11.Add(@("Tipo de checkpoint", $vm.CheckpointType))
    $r11.Add(@("Total de checkpoints", $snapshots.Count))
    Add-ReportTable @("Recurso", "Cantidad / Estado") $r11

    Add-Report "## Interpretación"
    Add-Report
    Add-Report "Pendiente de completar por el autor."
    Add-Report
    Add-Report "---"
    Add-Report
    Add-Report '*Generado automáticamente por `03-inventario-vm.ps1` (SOLO LECTURA; no se modificó la VM).*'

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($reportFile, ($report -join "`n") + "`n", $utf8NoBom)

    Write-Host "`nInforme local generado (excluido por .gitignore):" -ForegroundColor Green
    Write-Host $reportFile -ForegroundColor Cyan
    Write-Host "Revisa privacidad y completa la seccion Interpretacion antes de retirar el prefijo local-." -ForegroundColor Gray
}

Write-Host "`nVerificacion finalizada. No se modifico la VM." -ForegroundColor Cyan
