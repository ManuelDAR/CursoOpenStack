
# ─────────────────────────────────────────────────────────────
# Script:     01-verificar-host.ps1
# Módulo:     M2-1 · Host Hyper-V (Fase E2a)
# Impacto:    [READ-ONLY] Solo lectura
# Uso:        .\01-verificar-host.ps1
# Requisito:  Windows con Hyper-V instalado
#             PowerShell como administrador recomendado
# Plataforma: AMD / Intel
# Estado:     PROPUESTO — verificación previa del host
# Ejecuta en: Host de laboratorio Windows
# ─────────────────────────────────────────────────────────────

$ErrorActionPreference = "Continue"

$warnings = @()
$checks = @()

# ─────────────────────────────────────────────────────────────
# CONFIGURACION DEL INFORME MARKDOWN
# ─────────────────────────────────────────────────────────────

$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

$reportDir = Join-Path $projectRoot "reports\hyperv"

if (!(Test-Path $reportDir)) {
    New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
}

$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$reportFile = Join-Path $reportDir "${timestamp}_verificacion-host.md"

$report = [System.Collections.Generic.List[string]]::new()

function Add-Report {
    param([string]$Text = "")

    $report.Add($Text)
}

function Add-ReportTable {
    param(
        [string[]]$Headers,
        [object[]]$Rows
    )

    Add-Report ("| " + ($Headers -join " | ") + " |")
    Add-Report ("|" + (($Headers | ForEach-Object { "---" }) -join "|") + "|")

    foreach ($row in $Rows) {
        Add-Report ("| " + (($row | ForEach-Object {
            ([string]$_) -replace '\|', '\|' -replace "`r?`n", " "
        }) -join " | ") + " |")
    }

    Add-Report
}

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

# ─────────────────────────────────────────────────────────────
# 1. INFORMACIÓN DE WINDOWS
# ─────────────────────────────────────────────────────────────

Write-Section "1. VERSION DE WINDOWS"

$os = Get-ComputerInfo

$os | Select-Object WindowsProductName,
                    WindowsVersion,
                    OsBuildNumber |
    Format-List

# ─────────────────────────────────────────────────────────────
# 2. MODULO HYPER-V
# ─────────────────────────────────────────────────────────────

Write-Section "2. MODULO HYPER-V"

$hypervModule = Get-Module -ListAvailable Hyper-V

if ($hypervModule) {

    Import-Module Hyper-V -ErrorAction SilentlyContinue

    Write-Check "Modulo Hyper-V" $true "Version $($hypervModule[0].Version)"

} else {

    Write-Check "Modulo Hyper-V" $false "No se encontro el modulo."
    $warnings += "Modulo Hyper-V no disponible."
}

# ─────────────────────────────────────────────────────────────
# 3. VIRTUALIZACION DEL PROCESADOR Y FIRMWARE
# ─────────────────────────────────────────────────────────────

Write-Section "3. VIRTUALIZACION DEL PROCESADOR"

$cpu = Get-CimInstance Win32_Processor

$cpu | Select-Object Name,
                     VMMonitorModeExtensions,
                     VirtualizationFirmwareEnabled,
                     SecondLevelAddressTranslationExtensions |
    Format-List

$cpuVirtualization = $cpu | Where-Object {
    $_.VMMonitorModeExtensions -eq $true -and
    $_.VirtualizationFirmwareEnabled -eq $true -and
    $_.SecondLevelAddressTranslationExtensions -eq $true
}

if ($cpuVirtualization) {
    Write-Check "Virtualizacion CPU" $true "Extensiones y SLAT disponibles."
} else {
    Write-Check "Virtualizacion CPU" $false "Revisar SVM/AMD-V, VT-x y SLAT."
    $warnings += "No se pudieron confirmar todas las capacidades de virtualizacion."
}

# ─────────────────────────────────────────────────────────────
# 4. ESTADO DEL HIPERVISOR
# ─────────────────────────────────────────────────────────────

Write-Section "4. ESTADO DEL HIPERVISOR"

$computer = Get-CimInstance Win32_ComputerSystem

$computer | Select-Object HypervisorPresent | Format-List

if ($computer.HypervisorPresent) {
    Write-Check "Hipervisor" $true "Hyper-V detectado y activo."
} else {
    Write-Check "Hipervisor" $false "No se detecta un hipervisor activo."
    $warnings += "HypervisorPresent es False."
}

# ─────────────────────────────────────────────────────────────
# 5. SERVICIOS HYPER-V
# ─────────────────────────────────────────────────────────────

Write-Section "5. SERVICIOS HYPER-V"

$services = Get-Service vmms, vmcompute -ErrorAction SilentlyContinue

$services | Select-Object Name, Status, StartType | Format-Table -AutoSize

foreach ($service in $services) {

    if ($service.Status -eq "Running") {
        Write-Check $service.Name $true "En ejecucion."
    } else {
        Write-Check $service.Name $false "Estado: $($service.Status)"
        $warnings += "Servicio $($service.Name) no esta en ejecucion."
    }
}

# ─────────────────────────────────────────────────────────────
# 6. VERSIONES DE CONFIGURACION DE VM SOPORTADAS
# ─────────────────────────────────────────────────────────────

Write-Section "6. VERSIONES DE CONFIGURACION DE VM"

if (Get-Command Get-VMHostSupportedVersion -ErrorAction SilentlyContinue) {

    $versions = Get-VMHostSupportedVersion

    if ($versions) {

        $versions |
            Select-Object Name, Version, IsDefault |
            Format-Table -AutoSize

        $maxVersion = $versions |
            Sort-Object { [version]$_.Version } -Descending |
            Select-Object -First 1

        Write-Host "Version maxima reconocida: $($maxVersion.Version)" -ForegroundColor Green

    } else {

        Write-Host "No se encontraron versiones soportadas." -ForegroundColor Yellow
        $warnings += "No se pudieron consultar las versiones de VM."
    }

} else {

    Write-Host "Get-VMHostSupportedVersion no esta disponible." -ForegroundColor Yellow
    $warnings += "Cmdlet Get-VMHostSupportedVersion no disponible."
}

# ─────────────────────────────────────────────────────────────
# 7. INFORMACION DEL HOST HYPER-V
# ─────────────────────────────────────────────────────────────

Write-Section "7. CONFIGURACION DEL HOST"

if (Get-Command Get-VMHost -ErrorAction SilentlyContinue) {

    Get-VMHost |
        Select-Object ComputerName,
                      VirtualMachineMigrationEnabled,
                      VirtualMachinePath |
        Format-List

} else {

    Write-Host "No se pudo consultar Get-VMHost." -ForegroundColor Yellow
}

# ─────────────────────────────────────────────────────────────
# 8. MAQUINAS VIRTUALES EXISTENTES
# ─────────────────────────────────────────────────────────────

Write-Section "8. MAQUINAS VIRTUALES EXISTENTES"

$vms = Get-VM -ErrorAction SilentlyContinue

if ($vms) {

    $vms | Select-Object Name, Version, State | Format-Table -AutoSize

} else {

    Write-Host "No existen maquinas virtuales registradas." -ForegroundColor Yellow
}

# ─────────────────────────────────────────────────────────────
# 9. CONMUTADORES VIRTUALES
# ─────────────────────────────────────────────────────────────

Write-Section "9. CONMUTADORES VIRTUALES"

$switches = Get-VMSwitch -ErrorAction SilentlyContinue

if ($switches) {

    $switches | Select-Object Name, SwitchType | Format-Table -AutoSize

} else {

    Write-Host "No existen conmutadores virtuales registrados." -ForegroundColor Yellow
}

# ─────────────────────────────────────────────────────────────
# 10. REDES NAT
# ─────────────────────────────────────────────────────────────

Write-Section "10. REDES NAT EXISTENTES"

$nats = Get-NetNat -ErrorAction SilentlyContinue

if ($nats) {

    $nats |
        Select-Object Name, InternalIPInterfaceAddressPrefix |
        Format-Table -AutoSize

    Write-Warning "Existe al menos una red NetNat. Revisar antes de crear lab-nat."

    $warnings += "Existe una o mas redes NAT."

} else {

    Write-Host "No se detectaron redes NetNat existentes." -ForegroundColor Green
}

# ─────────────────────────────────────────────────────────────
# 11. VIRTUALIZACION ANIDADA
# ─────────────────────────────────────────────────────────────

Write-Section "11. VIRTUALIZACION ANIDADA"

if ($vms) {

    foreach ($vm in $vms) {

        $processor = Get-VMProcessor -VMName $vm.Name

        $processor |
            Select-Object @{Name="VM";Expression={$vm.Name}},
                          ExposeVirtualizationExtensions |
            Format-Table -AutoSize
    }

} else {

    Write-Host "No hay VMs para comprobar virtualizacion anidada." -ForegroundColor Yellow
}


# ─────────────────────────────────────────────────────────────
# 12. RESUMEN Y GENERACION DEL INFORME
# ─────────────────────────────────────────────────────────────

Write-Section "12. RESUMEN DE VERIFICACION"

$vmCount = @($vms).Count
$switchCount = @($switches).Count
$natCount = @($nats).Count

Write-Host "Sistema operativo : $($os.WindowsProductName)"
Write-Host "Compilacion       : $($os.OsBuildNumber)"
Write-Host "Procesador        : $($cpu[0].Name)"
Write-Host "Hipervisor activo : $($computer.HypervisorPresent)"
Write-Host "VMs registradas   : $vmCount"
Write-Host "Switches          : $switchCount"
Write-Host "Redes NAT         : $natCount"

Write-Host "`nAdvertencias detectadas: $($warnings.Count)" -ForegroundColor Cyan

if ($warnings.Count -gt 0) {
    foreach ($warning in $warnings) {
        Write-Host " - $warning" -ForegroundColor Yellow
    }
} else {
    Write-Host "No se detectaron advertencias." -ForegroundColor Green
}

# ─────────────────────────────────────────────────────────────
# GENERAR INFORME MARKDOWN
# ─────────────────────────────────────────────────────────────

Add-Report "# Informe de verificacion del host Hyper-V"
Add-Report
Add-Report "**Proyecto:** CursoOpenStack"
Add-Report "**Modulo:** M2-1 - Host Hyper-V"
Add-Report "**Fase:** E2a"
Add-Report "**Fecha:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Add-Report "**Equipo:** $($computer.Name)"
Add-Report "**Impacto:** READ-ONLY"
Add-Report

Add-Report "## 1. Sistema operativo"

Add-ReportTable @("Propiedad", "Valor") @(
    @("Windows", $os.WindowsProductName),
    @("Version", $os.WindowsVersion),
    @("Build", $os.OsBuildNumber)
)

Add-Report "## 2. Modulo Hyper-V"

Add-ReportTable @("Propiedad", "Valor") @(
    @("Modulo", "Hyper-V"),
    @("Version", $hypervModule[0].Version)
)

Add-Report "## 3. Procesador y virtualizacion"

Add-ReportTable @("Propiedad", "Valor") @(
    @("Procesador", $cpu[0].Name),
    @("VM Monitor Mode Extensions", $cpu[0].VMMonitorModeExtensions),
    @("Virtualizacion firmware", $cpu[0].VirtualizationFirmwareEnabled),
    @("SLAT", $cpu[0].SecondLevelAddressTranslationExtensions)
)

Add-Report "## 4. Estado del hipervisor"

Add-ReportTable @("Propiedad", "Valor") @(
    @("HypervisorPresent", $computer.HypervisorPresent)
)

Add-Report "## 5. Servicios Hyper-V"

$serviceRows = @(
    foreach ($service in $services) {
        @($service.Name, $service.Status, $service.StartType)
    }
)

Add-ReportTable @("Servicio", "Estado", "Inicio") $serviceRows

Add-Report "## 6. Versiones de configuracion de VM"

$versionRows = @(
    foreach ($version in $versions) {
        @($version.Name, $version.Version, $version.IsDefault)
    }
)

Add-ReportTable @("Nombre", "Version", "Predeterminada") $versionRows

Add-Report "## 7. Configuracion del host"

Add-ReportTable @("Propiedad", "Valor") @(
    @("Equipo", $vmHost.ComputerName),
    @("Migracion habilitada", $vmHost.VirtualMachineMigrationEnabled),
    @("Ruta de VMs", $vmHost.VirtualMachinePath)
)

Add-Report "## 8. Maquinas virtuales"

if ($vms) {
    $vmRows = @(
        foreach ($vm in $vms) {
            @($vm.Name, $vm.Version, $vm.State)
        }
    )

    Add-ReportTable @("Nombre", "Version", "Estado") $vmRows
} else {
    Add-Report "No existen maquinas virtuales registradas."
    Add-Report
}

Add-Report "## 9. Conmutadores virtuales"

if ($switches) {
    $switchRows = @(
        foreach ($switch in $switches) {
            @($switch.Name, $switch.SwitchType)
        }
    )

    Add-ReportTable @("Nombre", "Tipo") $switchRows
} else {
    Add-Report "No existen conmutadores virtuales."
    Add-Report
}

Add-Report "## 10. Redes NAT"

if ($nats) {
    $natRows = @(
        foreach ($nat in $nats) {
            @($nat.Name, $nat.InternalIPInterfaceAddressPrefix)
        }
    )

    Add-ReportTable @("Nombre", "Prefijo IP") $natRows
} else {
    Add-Report "No se detectaron redes NAT existentes."
    Add-Report
}

Add-Report "## 11. Virtualizacion anidada"

if ($vms) {
    $nestedRows = @(
        foreach ($vm in $vms) {
            $processor = Get-VMProcessor -VMName $vm.Name
            @($vm.Name, $processor.ExposeVirtualizationExtensions)
        }
    )

    Add-ReportTable @("VM", "ExposeVirtualizationExtensions") $nestedRows
} else {
    Add-Report "No hay VMs para comprobar virtualizacion anidada."
    Add-Report
}

Add-Report "## 12. Advertencias"

if ($warnings.Count -gt 0) {
    foreach ($warning in $warnings) {
        Add-Report "- $warning"
    }
} else {
    Add-Report "No se detectaron advertencias."
}

Add-Report
Add-Report "## 13. Resumen"

Add-ReportTable @("Indicador", "Resultado") @(
    @("VMs registradas", $vmCount),
    @("Conmutadores", $switchCount),
    @("Redes NAT", $natCount),
    @("Advertencias", $warnings.Count)
)

Add-Report
Add-Report "---"
Add-Report "*Generado automaticamente por 01-verificar-host.ps1*"
Add-Report "*No se modificaron recursos del host.*"

# Guardar UTF-8
$report | Set-Content -Path $reportFile -Encoding UTF8

Write-Host "`nInforme Markdown generado correctamente:" -ForegroundColor Green
Write-Host $reportFile -ForegroundColor Cyan