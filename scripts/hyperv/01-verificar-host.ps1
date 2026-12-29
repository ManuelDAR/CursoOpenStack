# ─────────────────────────────────────────────────────────────
# Script:     01-verificar-host.ps1
# Módulo:     M2-1 · Host Hyper-V (Fase E2a · OpenStack 2026.1 Gazpacho)
# Impacto:    [READ-ONLY] Solo lectura; no modifica ningún recurso del host.
#             Interactivo por defecto: si detecta advertencias permite revisarlas,
#             aprobarlas (retirándolas de advertencias pendientes con nota opcional)
#             y guarda el informe Markdown local-* en evidencias/2026.1/.
# Uso:        .\01-verificar-host.ps1
#             .\01-verificar-host.ps1 -NonInteractive
#             .\01-verificar-host.ps1 -NoReport
#             .\01-verificar-host.ps1 -OutputDir "C:\ruta\opcional"
# Requisito:  Windows 10 u 11 (o Windows Server 2016/2022+) con Hyper-V;
#             PowerShell como administrador recomendado (Get-VM, Get-NetNat)
# Plataforma: Genérica (Intel VT-x o AMD-V/SVM)
# Estado:     🟦 PROPUESTO — verificación previa interactiva del host (2026.1)
# Ejecuta en: Host de laboratorio Windows · PowerShell como administrador
# ─────────────────────────────────────────────────────────────

[CmdletBinding()]
param(
    [string]$OutputDir = "",
    [switch]$NoReport,
    [switch]$NonInteractive
)

$ErrorActionPreference = "Continue"

$warnings = [System.Collections.Generic.List[string]]::new()
$approvedWarnings = [System.Collections.Generic.List[object[]]]::new()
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

# ─────────────────────────────────────────────────────────────
# CONFIGURACION DE RUTA DE INFORME (evidencias/2026.1/)
# ─────────────────────────────────────────────────────────────

$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$reportDir = if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    Join-Path $projectRoot "evidencias\2026.1"
} else {
    $OutputDir
}

$dateIso = Get-Date -Format "yyyy-MM-dd"
$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$reportFile = Join-Path $reportDir "local-${timestamp}_m2-1_host-hyperv_host-windows.md"

$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    $warnings.Add("Ejecutado sin privilegios de administrador; algunos cmdlets de Hyper-V o NetNat pueden devolver datos incompletos.")
    Write-Check "Privilegios" $false "Se recomienda ejecutar PowerShell como administrador."
}

# ─────────────────────────────────────────────────────────────
# 1. SISTEMA OPERATIVO WINDOWS (10 / 11 / SERVER)
# ─────────────────────────────────────────────────────────────

Write-Section "1. VERSION DE WINDOWS"

$os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
if ($os) {
    $os | Select-Object Caption, Version, BuildNumber, OSArchitecture |
        Format-List | Out-Host
} else {
    Write-Check "Sistema operativo" $false "No se pudo consultar Win32_OperatingSystem."
    $warnings.Add("No se pudo consultar la informacion del sistema operativo.")
}

# ─────────────────────────────────────────────────────────────
# 2. MODULO HYPER-V
# ─────────────────────────────────────────────────────────────

Write-Section "2. MODULO HYPER-V"

$hypervModule = @(Get-Module -ListAvailable Hyper-V -ErrorAction SilentlyContinue)
$hypervVersion = "No disponible"

if ($hypervModule.Count -gt 0) {
    Import-Module Hyper-V -ErrorAction SilentlyContinue
    $hypervVersion = [string]$hypervModule[0].Version
    Write-Check "Modulo Hyper-V" $true "Version $hypervVersion"
} else {
    Write-Check "Modulo Hyper-V" $false "No se encontro el modulo Hyper-V."
    $warnings.Add("Modulo Hyper-V no disponible.")
}

# ─────────────────────────────────────────────────────────────
# 3. VIRTUALIZACION DEL PROCESADOR Y FIRMWARE (INTEL / AMD)
# ─────────────────────────────────────────────────────────────

Write-Section "3. VIRTUALIZACION DEL PROCESADOR"

$cpus = @(Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue)
$cpu = if ($cpus.Count -gt 0) { $cpus[0] } else { $null }
$cpuVendor = Get-CpuVendor $cpu

$computer = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
$hypervisorPresent = if ($computer) { [bool]$computer.HypervisorPresent } else { $false }
$totalRamGB = if ($computer -and $computer.TotalPhysicalMemory) {
    [math]::Round($computer.TotalPhysicalMemory / 1GB, 1)
} else {
    0
}

if ($cpu) {
    [PSCustomObject]@{
        PlataformaDetectada                     = "Host de laboratorio ($cpuVendor)"
        VMMonitorModeExtensions                 = $cpu.VMMonitorModeExtensions
        VirtualizationFirmwareEnabled           = $cpu.VirtualizationFirmwareEnabled
        SecondLevelAddressTranslationExtensions = $cpu.SecondLevelAddressTranslationExtensions
        NumberOfCores                           = $cpu.NumberOfCores
        NumberOfLogicalProcessors               = $cpu.NumberOfLogicalProcessors
        MemoriaFisicaGB                         = $totalRamGB
    } | Format-List | Out-Host

    $cpuVirtOk = (
        $cpu.VMMonitorModeExtensions -eq $true -and
        $cpu.VirtualizationFirmwareEnabled -eq $true -and
        $cpu.SecondLevelAddressTranslationExtensions -eq $true
    )
    if ($cpuVirtOk) {
        Write-Check "Virtualizacion CPU ($cpuVendor)" $true "Extensiones VT-x/AMD-V y SLAT disponibles."
    } elseif ($hypervisorPresent) {
        Write-Check "Virtualizacion CPU ($cpuVendor)" $false "Algunos indicadores WMI aparecen en False cuando Hyper-V ya esta activo (normal en Windows 10/11 si HypervisorPresent es True)."
        $warnings.Add("Indicadores WMI de virtualizacion en CPU/firmware parcialmente en False mientras HypervisorPresent=True (habitual con Hyper-V activo; revisar y aprobar si corresponde).")
    } else {
        Write-Check "Virtualizacion CPU ($cpuVendor)" $false "Revisar VT-x/AMD-V y SLAT en BIOS/UEFI."
        $warnings.Add("No se pudieron confirmar todas las capacidades de virtualizacion en CPU/firmware.")
    }
} else {
    Write-Check "Virtualizacion CPU" $false "No se pudo consultar Win32_Processor."
    $warnings.Add("No se pudo consultar Win32_Processor.")
}

# ─────────────────────────────────────────────────────────────
# 4. ESTADO DEL HIPERVISOR
# ─────────────────────────────────────────────────────────────

Write-Section "4. ESTADO DEL HIPERVISOR"

[PSCustomObject]@{
    HypervisorPresent = $hypervisorPresent
} | Format-List | Out-Host

if ($hypervisorPresent) {
    Write-Check "Hipervisor" $true "Hyper-V detectado y activo."
} else {
    Write-Check "Hipervisor" $false "No se detecta un hipervisor activo."
    $warnings.Add("HypervisorPresent es False.")
}

# ─────────────────────────────────────────────────────────────
# 5. SERVICIOS HYPER-V
# ─────────────────────────────────────────────────────────────

Write-Section "5. SERVICIOS HYPER-V"

$services = @(Get-Service vmms, vmcompute -ErrorAction SilentlyContinue)
if ($services.Count -gt 0) {
    $services | Select-Object Name, Status, StartType | Format-Table -AutoSize | Out-Host
    foreach ($service in $services) {
        if ($service.Status -eq "Running") {
            Write-Check $service.Name $true "En ejecucion."
        } else {
            Write-Check $service.Name $false "Estado: $($service.Status)"
            $warnings.Add("Servicio $($service.Name) no esta en ejecucion ($($service.Status)).")
        }
    }
} else {
    Write-Check "Servicios Hyper-V" $false "No se encontraron vmms ni vmcompute."
    $warnings.Add("No se encontraron los servicios vmms/vmcompute.")
}

# ─────────────────────────────────────────────────────────────
# 6. VERSIONES DE CONFIGURACION DE VM SOPORTADAS
# ─────────────────────────────────────────────────────────────

Write-Section "6. VERSIONES DE CONFIGURACION DE VM"

$versions = @()
$maxVersionText = "No disponible"

if (Get-Command Get-VMHostSupportedVersion -ErrorAction SilentlyContinue) {
    $versions = @(Get-VMHostSupportedVersion -ErrorAction SilentlyContinue)
    if ($versions.Count -gt 0) {
        $versions | Select-Object Name, Version, IsDefault | Format-Table -AutoSize | Out-Host
        $maxVersion = $versions |
            Sort-Object { [version]$_.Version } -Descending |
            Select-Object -First 1
        $maxVersionText = [string]$maxVersion.Version
        Write-Host "Version maxima reconocida: $maxVersionText (AMD exige >= 9.3; Intel exige >= 8.0)" -ForegroundColor Green
    } else {
        Write-Host "No se encontraron versiones soportadas." -ForegroundColor Yellow
        $warnings.Add("No se pudieron consultar las versiones soportadas de VM.")
    }
} else {
    Write-Host "Get-VMHostSupportedVersion no esta disponible." -ForegroundColor Yellow
    $warnings.Add("Cmdlet Get-VMHostSupportedVersion no disponible.")
}

# ─────────────────────────────────────────────────────────────
# 7. CONFIGURACION DEL HOST HYPER-V
# ─────────────────────────────────────────────────────────────

Write-Section "7. CONFIGURACION DEL HOST HYPER-V"

$vmHost = $null
if (Get-Command Get-VMHost -ErrorAction SilentlyContinue) {
    $vmHost = Get-VMHost -ErrorAction SilentlyContinue
    if ($vmHost) {
        [PSCustomObject]@{
            Entorno                        = "Host de laboratorio ($cpuVendor)"
            VirtualMachineMigrationEnabled = $vmHost.VirtualMachineMigrationEnabled
            VirtualMachinePath             = Protect-PersonalPath $vmHost.VirtualMachinePath
            VirtualHardDiskPath            = Protect-PersonalPath $vmHost.VirtualHardDiskPath
        } | Format-List | Out-Host
    } else {
        Write-Host "No se pudo consultar Get-VMHost (verifica privilegios de administrador)." -ForegroundColor Yellow
        $warnings.Add("Get-VMHost no devolvio datos.")
    }
} else {
    Write-Host "Get-VMHost no esta disponible." -ForegroundColor Yellow
    $warnings.Add("Cmdlet Get-VMHost no disponible.")
}

# ─────────────────────────────────────────────────────────────
# 8. MAQUINAS VIRTUALES EXISTENTES
# ─────────────────────────────────────────────────────────────

Write-Section "8. MAQUINAS VIRTUALES EXISTENTES"

$vms = @()
if (Get-Command Get-VM -ErrorAction SilentlyContinue) {
    $vms = @(Get-VM -ErrorAction SilentlyContinue)
}
if ($vms.Count -gt 0) {
    $vms | Select-Object Name, Generation, Version, State | Format-Table -AutoSize | Out-Host
} else {
    Write-Host "No existen maquinas virtuales registradas." -ForegroundColor Yellow
}

# ─────────────────────────────────────────────────────────────
# 9. CONMUTADORES VIRTUALES
# ─────────────────────────────────────────────────────────────

Write-Section "9. CONMUTADORES VIRTUALES"

$switches = @()
if (Get-Command Get-VMSwitch -ErrorAction SilentlyContinue) {
    $switches = @(Get-VMSwitch -ErrorAction SilentlyContinue)
}
if ($switches.Count -gt 0) {
    $switches | Select-Object Name, SwitchType | Format-Table -AutoSize | Out-Host
} else {
    Write-Host "No existen conmutadores virtuales registrados." -ForegroundColor Yellow
}

# ─────────────────────────────────────────────────────────────
# 10. REDES NAT EXISTENTES
# ─────────────────────────────────────────────────────────────

Write-Section "10. REDES NAT EXISTENTES"

$nats = @()
if (Get-Command Get-NetNat -ErrorAction SilentlyContinue) {
    $nats = @(Get-NetNat -ErrorAction SilentlyContinue)
}
if ($nats.Count -gt 0) {
    $nats | Select-Object Name, InternalIPInterfaceAddressPrefix | Format-Table -AutoSize | Out-Host
    $natSummary = ($nats | ForEach-Object { "$($_.Name) ($($_.InternalIPInterfaceAddressPrefix))" }) -join ", "
    Write-Warning "Se detecto red NetNat activa: $natSummary. Windows solo admite una red NetNat interna por host."
    if ($nats.Count -eq 1 -and $nats[0].Name -eq "lab-nat") {
        $warnings.Add("Red NetNat existente: $natSummary (si ya corresponde a este laboratorio, puedes aprobar esta advertencia).")
    } else {
        $warnings.Add("Existe al menos una red NetNat en el host: $natSummary (revisar antes de crear lab-nat).")
    }
} else {
    Write-Host "No se detectaron redes NetNat existentes." -ForegroundColor Green
}

# ─────────────────────────────────────────────────────────────
# 11. VIRTUALIZACION ANIDADA EN VMs EXISTENTES
# ─────────────────────────────────────────────────────────────

Write-Section "11. VIRTUALIZACION ANIDADA"

$nestedList = @()
if ($vms.Count -gt 0) {
    $nestedList = @(
        foreach ($vm in $vms) {
            $proc = Get-VMProcessor -VMName $vm.Name -ErrorAction SilentlyContinue
            [PSCustomObject]@{
                VM                             = $vm.Name
                ExposeVirtualizationExtensions = if ($proc) { $proc.ExposeVirtualizationExtensions } else { "No disponible" }
            }
        }
    )
    $nestedList | Format-Table -AutoSize | Out-Host
} else {
    Write-Host "No hay VMs para comprobar virtualizacion anidada." -ForegroundColor Yellow
}

# ─────────────────────────────────────────────────────────────
# 12. REVISION INTERACTIVA DE ADVERTENCIAS
# ─────────────────────────────────────────────────────────────

$pendingWarnings = [System.Collections.Generic.List[string]]::new()
foreach ($w in $warnings) { $pendingWarnings.Add($w) }

if ($warnings.Count -gt 0 -and -not $NonInteractive) {
    Write-Section "12. REVISION INTERACTIVA DE ADVERTENCIAS"
    Write-Host "Se detectaron $($warnings.Count) advertencia(s). Puedes decidir cuales son esperadas o no" -ForegroundColor Cyan
    Write-Host "bloqueantes para aprobarlas y retirarlas de las advertencias pendientes del informe." -ForegroundColor Cyan

    $pendingWarnings = [System.Collections.Generic.List[string]]::new()
    $idx = 0
    foreach ($w in $warnings) {
        $idx++
        Write-Host "`n[$idx/$($warnings.Count)] $w" -ForegroundColor Yellow
        $ans = Read-Host "¿Aprobar esta advertencia y retirarla de pendientes? [S/N] (Enter = N, conservar)"
        if ($ans -match '^(s|si|sí|y|yes)$') {
            $note = Read-Host "Motivo o nota breve opcional (Enter para 'Aprobada por el autor')"
            if ([string]::IsNullOrWhiteSpace($note)) {
                $note = "Aprobada por el autor en revisión interactiva"
            }
            $approvedWarnings.Add(@($w, $note))
            Write-Host "  -> Advertencia aprobada y retirada de pendientes." -ForegroundColor Green
        } else {
            $pendingWarnings.Add($w)
            Write-Host "  -> Conservada como advertencia pendiente." -ForegroundColor Gray
        }
    }
}

# ─────────────────────────────────────────────────────────────
# 13. RESUMEN EN CONSOLA
# ─────────────────────────────────────────────────────────────

Write-Section "13. RESUMEN DE VERIFICACION"

$vmCount = $vms.Count
$switchCount = $switches.Count
$natCount = $nats.Count

Write-Host "Sistema operativo        : $(if ($os) { $os.Caption } else { 'No disponible' })"
Write-Host "Compilacion              : $(if ($os) { $os.BuildNumber } else { 'No disponible' })"
Write-Host "Plataforma               : Host de laboratorio ($cpuVendor)"
Write-Host "Memoria fisica           : $totalRamGB GB"
Write-Host "Hipervisor activo        : $hypervisorPresent"
Write-Host "Version max. VM          : $maxVersionText"
Write-Host "VMs registradas          : $vmCount"
Write-Host "Switches                 : $switchCount"
Write-Host "Redes NAT                : $natCount"
Write-Host "Advertencias aprobadas   : $($approvedWarnings.Count)" -ForegroundColor Green
Write-Host "Advertencias pendientes  : $($pendingWarnings.Count)" -ForegroundColor $(if ($pendingWarnings.Count -eq 0) { "Green" } else { "Yellow" })

if ($pendingWarnings.Count -gt 0) {
    foreach ($w in $pendingWarnings) {
        Write-Host " - [PENDIENTE] $w" -ForegroundColor Yellow
    }
} else {
    Write-Host "No quedan advertencias pendientes." -ForegroundColor Green
}

# ─────────────────────────────────────────────────────────────
# 14. GENERAR INFORME MARKDOWN (evidencias/2026.1/local-*)
# ─────────────────────────────────────────────────────────────

if (-not $NoReport) {
    if (-not (Test-Path -LiteralPath $reportDir)) {
        New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
    }
    if (Test-Path -LiteralPath $reportFile) {
        throw "El archivo de informe ya existe y no se sobrescribira: $reportFile"
    }

    $osCaption = if ($os) { $os.Caption } else { "Windows" }
    $privLabel = if ($isAdmin) { "PowerShell administrador" } else { "PowerShell usuario estándar" }
    $modeLabel = if ($NonInteractive) { "SOLO LECTURA / NO INTERACTIVO" } else { "SOLO LECTURA / INTERACTIVO" }

    Add-Report "# Evidencia: M2-1 · Verificación del host Hyper-V"
    Add-Report
    $metaRows = New-RowList
    $metaRows.Add(@("**Fecha**", $dateIso))
    $metaRows.Add(@("**Nodo / Entorno**", "Host de laboratorio ($cpuVendor) · nombre de equipo [valor enmascarado por el script]"))
    $metaRows.Add(@("**Módulo / Laboratorio**", "M2-1 · §A.1 Comprobaciones iniciales del host Hyper-V"))
    $metaRows.Add(@("**Tipo de captura**", "En ejecución (``scripts/hyperv/01-verificar-host.ps1``, $modeLabel)"))
    $metaRows.Add(@("**Usuario / Privilegios**", "[valor enmascarado por el script] · $privLabel"))
    $metaRows.Add(@("**Comando(s)**", '`.\scripts\hyperv\01-verificar-host.ps1`'))
    $metaRows.Add(@("**Versión relevante**", "$osCaption (build $(if ($os) { $os.BuildNumber } else { 'N/D' })) · OpenStack 2026.1 Gazpacho"))
    Add-ReportTable @("Campo", "Valor") $metaRows

    Add-Report "## 1. Sistema operativo"
    Add-Report
    $r1 = New-RowList
    $r1.Add(@("Windows", $(if ($os) { $os.Caption } else { $null })))
    $r1.Add(@("Versión", $(if ($os) { $os.Version } else { $null })))
    $r1.Add(@("Build", $(if ($os) { $os.BuildNumber } else { $null })))
    $r1.Add(@("Arquitectura", $(if ($os) { $os.OSArchitecture } else { $null })))
    Add-ReportTable @("Propiedad", "Valor") $r1

    Add-Report "## 2. Módulo Hyper-V"
    Add-Report
    $r2 = New-RowList
    $r2.Add(@("Módulo", "Hyper-V"))
    $r2.Add(@("Disponible", ($hypervModule.Count -gt 0)))
    $r2.Add(@("Versión", $hypervVersion))
    Add-ReportTable @("Propiedad", "Valor") $r2

    Add-Report "## 3. Procesador, memoria y virtualización"
    Add-Report
    $r3 = New-RowList
    $r3.Add(@("Plataforma", "Host de laboratorio ($cpuVendor) · modelo exacto [valor enmascarado por el script]"))
    $r3.Add(@("VM Monitor Mode Extensions", $(if ($cpu) { $cpu.VMMonitorModeExtensions } else { $null })))
    $r3.Add(@("Virtualización en firmware", $(if ($cpu) { $cpu.VirtualizationFirmwareEnabled } else { $null })))
    $r3.Add(@("SLAT", $(if ($cpu) { $cpu.SecondLevelAddressTranslationExtensions } else { $null })))
    $r3.Add(@("Núcleos / Hilos lógicos", $(if ($cpu) { "$($cpu.NumberOfCores) / $($cpu.NumberOfLogicalProcessors)" } else { $null })))
    $r3.Add(@("Memoria física total", "$totalRamGB GB"))
    Add-ReportTable @("Propiedad", "Valor") $r3

    Add-Report "## 4. Estado del hipervisor"
    Add-Report
    $r4 = New-RowList
    $r4.Add(@("HypervisorPresent", $hypervisorPresent))
    Add-ReportTable @("Propiedad", "Valor") $r4

    Add-Report "## 5. Servicios Hyper-V"
    Add-Report
    $r5 = New-RowList
    foreach ($service in $services) {
        $r5.Add(@($service.Name, $service.Status, $service.StartType))
    }
    Add-ReportTable @("Servicio", "Estado", "Inicio") $r5

    Add-Report "## 6. Versiones de configuración de VM soportadas"
    Add-Report
    $r6 = New-RowList
    foreach ($version in $versions) {
        $r6.Add(@($version.Name, $version.Version, $version.IsDefault))
    }
    Add-ReportTable @("Nombre", "Versión", "Predeterminada") $r6

    Add-Report "## 7. Configuración del host Hyper-V"
    Add-Report
    $r7 = New-RowList
    $r7.Add(@("Equipo", "[valor enmascarado por el script]"))
    $r7.Add(@("Migración habilitada", $(if ($vmHost) { $vmHost.VirtualMachineMigrationEnabled } else { $null })))
    $r7.Add(@("Ruta de VMs", $(if ($vmHost) { Protect-PersonalPath $vmHost.VirtualMachinePath } else { $null })))
    $r7.Add(@("Ruta de discos virtuales", $(if ($vmHost) { Protect-PersonalPath $vmHost.VirtualHardDiskPath } else { $null })))
    Add-ReportTable @("Propiedad", "Valor") $r7

    Add-Report "## 8. Máquinas virtuales existentes"
    Add-Report
    $r8 = New-RowList
    foreach ($vm in $vms) {
        $r8.Add(@($vm.Name, $vm.Generation, $vm.Version, $vm.State))
    }
    Add-ReportTable @("Nombre", "Generación", "Versión", "Estado") $r8

    Add-Report "## 9. Conmutadores virtuales"
    Add-Report
    $r9 = New-RowList
    foreach ($sw in $switches) {
        $r9.Add(@($sw.Name, $sw.SwitchType))
    }
    Add-ReportTable @("Nombre", "Tipo") $r9

    Add-Report "## 10. Redes NAT existentes"
    Add-Report
    $r10 = New-RowList
    foreach ($n in $nats) {
        $r10.Add(@($n.Name, $n.InternalIPInterfaceAddressPrefix))
    }
    Add-ReportTable @("Nombre", "Prefijo IP") $r10

    Add-Report "## 11. Virtualización anidada en VMs existentes"
    Add-Report
    $r11 = New-RowList
    foreach ($item in $nestedList) {
        $r11.Add(@($item.VM, $item.ExposeVirtualizationExtensions))
    }
    Add-ReportTable @("VM", "ExposeVirtualizationExtensions") $r11

    Add-Report "## 12. Advertencias pendientes"
    Add-Report
    if ($pendingWarnings.Count -gt 0) {
        foreach ($w in $pendingWarnings) {
            Add-Report "- $w"
        }
        Add-Report
    } else {
        Add-Report "No quedan advertencias pendientes."
        Add-Report
    }

    if ($approvedWarnings.Count -gt 0) {
        Add-Report "### 12.1 Advertencias aprobadas por el autor"
        Add-Report
        Add-ReportTable @("Advertencia revisada", "Decisión / Nota") $approvedWarnings
    }

    Add-Report "## 13. Resumen"
    Add-Report
    $r13 = New-RowList
    $r13.Add(@("Versión máxima de VM", $maxVersionText))
    $r13.Add(@("VMs registradas", $vmCount))
    $r13.Add(@("Conmutadores virtuales", $switchCount))
    $r13.Add(@("Redes NAT", $natCount))
    $r13.Add(@("Advertencias aprobadas", $approvedWarnings.Count))
    $r13.Add(@("Advertencias pendientes", $pendingWarnings.Count))
    Add-ReportTable @("Indicador", "Resultado") $r13

    Add-Report "## Interpretación"
    Add-Report
    Add-Report "Pendiente de completar por el autor."
    Add-Report
    Add-Report "---"
    Add-Report
    Add-Report '*Generado automáticamente por `01-verificar-host.ps1` (SOLO LECTURA; no se modificaron recursos del host).*'

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($reportFile, ($report -join "`n") + "`n", $utf8NoBom)

    Write-Host "`nInforme local generado (excluido por .gitignore):" -ForegroundColor Green
    Write-Host $reportFile -ForegroundColor Cyan
    Write-Host "Revisa privacidad y completa la seccion Interpretacion antes de retirar el prefijo local-." -ForegroundColor Gray
}
