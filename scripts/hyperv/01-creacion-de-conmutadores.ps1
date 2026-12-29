# ─────────────────────────────────────────────────────────────
# Script:     01-creacion-de-conmutadores.ps1
# Módulo:     M2-1 · Host Hyper-V (§A.3 Conmutadores y NAT · OpenStack 2026.1)
# Impacto:    [MODIFICA / DESTRUCTIVO-POTENCIAL] Crea, conserva, elimina o recrea
#             únicamente las redes del laboratorio (lab-mgmt, lab-provider y lab-nat).
#             Interactivo por defecto:
#             - Si detecta redes existentes del laboratorio, muestra SOLO sus detalles
#               y pregunta si deseas [C] conservarlas (por defecto), [E] eliminarlas
#               o [R] recrearlas (exigiendo confirmación explícita escrita).
#             - Si no existen, permite [S] simular (por defecto) o [A] crearlas.
#             - Con -WhatIf explícito o -NonInteractive nunca modifica sin -WhatIf:$false.
#             Guarda siempre un informe Markdown local-* en evidencias/2026.1/.
# Uso:        .\01-creacion-de-conmutadores.ps1                     (asistente interactivo)
#             .\01-creacion-de-conmutadores.ps1 -WhatIf             (simulación forzada)
#             .\01-creacion-de-conmutadores.ps1 -NonInteractive -WhatIf:$false
#             .\01-creacion-de-conmutadores.ps1 -NoReport
# Requisito:  Windows 10 u 11 (o Windows Server 2016/2022+) con Hyper-V;
#             PowerShell como administrador
# Plataforma: Genérica (Intel VT-x o AMD-V/SVM)
# Estado:     🟦 PROPUESTO — gestión interactiva de redes del laboratorio (2026.1)
# Ejecuta en: Host de laboratorio Windows · PowerShell como administrador
# Reversión:  Remove-NetNat -Name "lab-nat"; Remove-VMSwitch -Name "lab-mgmt";
#             Remove-VMSwitch -Name "lab-provider"
# ─────────────────────────────────────────────────────────────

[CmdletBinding()]
param(
    [string]$MgmtSwitchName = "lab-mgmt",
    [string]$MgmtHostIP = "172.16.10.1",
    [int]$MgmtPrefixLength = 24,
    [string]$MgmtSubnet = "172.16.10.0/24",
    [string]$ProviderSwitchName = "lab-provider",
    [string]$ProviderHostIP = "172.16.30.1",
    [int]$ProviderPrefixLength = 24,
    [string]$NatName = "lab-nat",
    [string]$OutputDir = "",
    [switch]$NoReport,
    [switch]$NonInteractive,
    [switch]$WhatIf = $true
)

$ErrorActionPreference = "Stop"

$whatIfExplicit = $PSBoundParameters.ContainsKey("WhatIf")
$warnings = [System.Collections.Generic.List[string]]::new()
$actions = [System.Collections.Generic.List[string]]::new()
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

function Get-LabNetworkState {
    param(
        [string]$MgmtName,
        [string]$ProvName,
        [string]$LabNatName
    )

    $labSwitchNames = @($MgmtName, $ProvName)
    $labIfAliases = @("vEthernet ($MgmtName)", "vEthernet ($ProvName)")

    $labSwitches = @(
        Get-VMSwitch -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -in $labSwitchNames }
    )
    $labIPs = @(
        Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
            Where-Object { $_.InterfaceAlias -in $labIfAliases }
    )
    $allNats = @(Get-NetNat -ErrorAction SilentlyContinue)
    $labNats = @($allNats | Where-Object { $_.Name -eq $LabNatName })
    $otherNats = @($allNats | Where-Object { $_.Name -ne $LabNatName })

    $attachedVms = @(
        Get-VMNetworkAdapter -VMName * -ErrorAction SilentlyContinue |
            Where-Object { $_.SwitchName -in $labSwitchNames }
    )

    return [PSCustomObject]@{
        LabSwitches = $labSwitches
        LabIPs      = $labIPs
        LabNats     = $labNats
        OtherNats   = $otherNats
        AttachedVms = $attachedVms
    }
}

function Show-LabNetworkState {
    param($LabState)

    Write-Host "`nConmutadores del laboratorio:" -ForegroundColor Cyan
    if ($LabState.LabSwitches.Count -gt 0) {
        $LabState.LabSwitches | Select-Object Name, SwitchType, AllowManagementOS | Format-Table -AutoSize | Out-Host
    } else {
        Write-Host "  (Sin conmutadores del laboratorio)" -ForegroundColor Gray
    }

    Write-Host "Direcciones IPv4 en adaptadores vEthernet del laboratorio:" -ForegroundColor Cyan
    if ($LabState.LabIPs.Count -gt 0) {
        $LabState.LabIPs | Select-Object InterfaceAlias, IPAddress, PrefixLength, AddressState | Format-Table -AutoSize | Out-Host
    } else {
        Write-Host "  (Sin direcciones IPv4 del laboratorio)" -ForegroundColor Gray
    }

    Write-Host "Red NAT del laboratorio:" -ForegroundColor Cyan
    if ($LabState.LabNats.Count -gt 0) {
        $LabState.LabNats | Select-Object Name, InternalIPInterfaceAddressPrefix, Active | Format-Table -AutoSize | Out-Host
    } else {
        Write-Host "  (Sin red NAT '$NatName')" -ForegroundColor Gray
    }
}

function Remove-LabNetworks {
    param(
        [string]$MgmtName,
        [string]$ProvName,
        [string]$LabNatName,
        [bool]$Simulate
    )

    $existingLabNat = Get-NetNat -Name $LabNatName -ErrorAction SilentlyContinue
    if ($existingLabNat) {
        if ($Simulate) {
            $actions.Add("[SIMULACIÓN] Se eliminaría la red NAT '$LabNatName'.")
        } else {
            Remove-NetNat -Name $LabNatName -Confirm:$false
            $actions.Add("Red NAT '$LabNatName' eliminada.")
            Write-Check $LabNatName $true "Red NAT eliminada."
        }
    }

    foreach ($swName in @($MgmtName, $ProvName)) {
        $existingSw = Get-VMSwitch -Name $swName -ErrorAction SilentlyContinue
        if ($existingSw) {
            if ($Simulate) {
                $actions.Add("[SIMULACIÓN] Se eliminaría el conmutador interno '$swName' y su adaptador vEthernet.")
            } else {
                Remove-VMSwitch -Name $swName -Force
                $actions.Add("Conmutador interno '$swName' eliminado.")
                Write-Check $swName $true "Conmutador interno eliminado."
            }
        }
    }
}

function New-LabNetworks {
    param([bool]$Simulate)

    if ($Simulate) {
        $actions.Add("[SIMULACIÓN] Se crearía el switch interno '$MgmtSwitchName' con IP '$MgmtHostIP/$MgmtPrefixLength' y NAT '$NatName' ('$MgmtSubnet').")
        $actions.Add("[SIMULACIÓN] Se crearía el switch interno '$ProviderSwitchName' con IP '$ProviderHostIP/$ProviderPrefixLength' (sin NAT).")
        return
    }

    New-VMSwitch -Name $MgmtSwitchName -SwitchType Internal | Out-Null
    $actions.Add("Switch interno '$MgmtSwitchName' creado.")
    Write-Check $MgmtSwitchName $true "Switch interno creado."

    New-VMSwitch -Name $ProviderSwitchName -SwitchType Internal | Out-Null
    $actions.Add("Switch interno '$ProviderSwitchName' creado.")
    Write-Check $ProviderSwitchName $true "Switch interno creado."

    $ifMgmt = Get-NetAdapter -Name "vEthernet ($MgmtSwitchName)"
    New-NetIPAddress -IPAddress $MgmtHostIP -PrefixLength $MgmtPrefixLength -InterfaceIndex $ifMgmt.ifIndex | Out-Null
    New-NetNat -Name $NatName -InternalIPInterfaceAddressPrefix $MgmtSubnet | Out-Null
    $actions.Add("IP '$MgmtHostIP/$MgmtPrefixLength' asignada en 'vEthernet ($MgmtSwitchName)' y red NAT '$NatName' ('$MgmtSubnet') creada.")
    Write-Check $MgmtSwitchName $true "Configurada: $MgmtHostIP/$MgmtPrefixLength + NAT $NatName ($MgmtSubnet)"

    $ifProv = Get-NetAdapter -Name "vEthernet ($ProviderSwitchName)"
    New-NetIPAddress -IPAddress $ProviderHostIP -PrefixLength $ProviderPrefixLength -InterfaceIndex $ifProv.ifIndex | Out-Null
    $actions.Add("IP '$ProviderHostIP/$ProviderPrefixLength' asignada en 'vEthernet ($ProviderSwitchName)' (sin NAT).")
    Write-Check $ProviderSwitchName $true "Configurada: $ProviderHostIP/$ProviderPrefixLength (sin NAT)"
}

function Write-LabNetworkReport {
    param(
        [string]$ReportPath,
        [string]$ReportDirectory,
        [string]$DateIso,
        [string]$CpuVendor,
        [string]$OsCaption,
        [string]$OsBuild,
        [string]$ExecutionOutcome,
        [string]$ModeLabel,
        $LabState,
        [System.Collections.Generic.List[string]]$ActionList,
        [System.Collections.Generic.List[string]]$WarningList
    )

    if (-not (Test-Path -LiteralPath $ReportDirectory)) {
        New-Item -ItemType Directory -Path $ReportDirectory -Force | Out-Null
    }
    if (Test-Path -LiteralPath $ReportPath) {
        throw "El archivo de informe ya existe y no se sobrescribira: $ReportPath"
    }

    $cmdShown = if ($NonInteractive -and -not $WhatIf) {
        '`.\scripts\hyperv\01-creacion-de-conmutadores.ps1 -NonInteractive -WhatIf:$false`'
    } elseif ($whatIfExplicit -and $WhatIf) {
        '`.\scripts\hyperv\01-creacion-de-conmutadores.ps1 -WhatIf`'
    } else {
        '`.\scripts\hyperv\01-creacion-de-conmutadores.ps1`'
    }

    Add-Report "# Evidencia: M2-1 · Conmutadores virtuales y red NAT del laboratorio"
    Add-Report
    $meta = New-RowList
    $meta.Add(@("**Fecha**", $DateIso))
    $meta.Add(@("**Nodo / Entorno**", "Host de laboratorio ($CpuVendor) · nombre de equipo [valor enmascarado por el script]"))
    $meta.Add(@("**Módulo / Laboratorio**", "M2-1 · §A.3 Conmutadores virtuales y red NAT"))
    $meta.Add(@("**Tipo de captura**", "En ejecución (``scripts/hyperv/01-creacion-de-conmutadores.ps1``, $ModeLabel)"))
    $meta.Add(@("**Usuario / Privilegios**", "[valor enmascarado por el script] · PowerShell administrador"))
    $meta.Add(@("**Comando(s)**", $cmdShown))
    $meta.Add(@("**Versión relevante**", "$OsCaption (build $OsBuild) · OpenStack 2026.1 Gazpacho"))
    Add-ReportTable @("Campo", "Valor") $meta

    Add-Report "## 1. Resultado de la ejecución"
    Add-Report
    Add-Report $ExecutionOutcome
    Add-Report

    Add-Report "## 2. Conmutadores virtuales del laboratorio"
    Add-Report
    $swRows = New-RowList
    foreach ($sw in $LabState.LabSwitches) {
        $swRows.Add(@($sw.Name, $sw.SwitchType, $sw.AllowManagementOS))
    }
    Add-ReportTable @("Nombre", "Tipo", "AllowManagementOS") $swRows

    Add-Report "## 3. Direcciones IPv4 en adaptadores vEthernet del laboratorio"
    Add-Report
    $ipRows = New-RowList
    foreach ($ip in $LabState.LabIPs) {
        $ipRows.Add(@($ip.InterfaceAlias, $ip.IPAddress, $ip.PrefixLength, $ip.AddressState))
    }
    Add-ReportTable @("Adaptador", "Dirección IPv4", "Prefijo", "Estado") $ipRows

    Add-Report "## 4. Red NAT del laboratorio"
    Add-Report
    $natRows = New-RowList
    foreach ($n in $LabState.LabNats) {
        $natRows.Add(@($n.Name, $n.InternalIPInterfaceAddressPrefix, $n.Active))
    }
    Add-ReportTable @("Nombre", "Prefijo interno", "Activa") $natRows

    Add-Report "## 5. Acciones registradas"
    Add-Report
    if ($ActionList.Count -gt 0) {
        foreach ($act in $ActionList) { Add-Report "- $act" }
        Add-Report
    } else {
        Add-Report "No se realizaron cambios en el host."
        Add-Report
    }

    Add-Report "## 6. Advertencias"
    Add-Report
    if ($WarningList.Count -gt 0) {
        foreach ($w in $WarningList) { Add-Report "- $w" }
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
    Add-Report '*Generado automáticamente por `01-creacion-de-conmutadores.ps1` (solo se informan las redes del laboratorio).*'

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($ReportPath, ($report -join "`n") + "`n", $utf8NoBom)

    Write-Host "`nInforme local generado (excluido por .gitignore):" -ForegroundColor Green
    Write-Host $ReportPath -ForegroundColor Cyan
    Write-Host "Revisa privacidad y completa la seccion Interpretacion antes de retirar el prefijo local-." -ForegroundColor Gray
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
$reportFile = Join-Path $reportDir "local-${timestamp}_m2-1_switches-nat_host-windows.md"

# ─────────────────────────────────────────────────────────────
# 1. VERIFICACION PREVIA (PRIVILEGIOS, HYPER-V Y REDES EXISTENTES)
# ─────────────────────────────────────────────────────────────

Write-Section "1. VERIFICACION PREVIA DE REDES DEL LABORATORIO"

$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Ejecuta PowerShell como administrador para consultar, crear o eliminar switches y redes NAT."
}

$os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
$osCaption = if ($os) { $os.Caption } else { "Windows" }
$osBuild = if ($os) { [string]$os.BuildNumber } else { "N/D" }
$cpus = @(Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue)
$cpuVendor = Get-CpuVendor $(if ($cpus.Count -gt 0) { $cpus[0] } else { $null })

Import-Module Hyper-V -ErrorAction Stop

$stateBefore = Get-LabNetworkState -MgmtName $MgmtSwitchName -ProvName $ProviderSwitchName -LabNatName $NatName

$labAlreadyExists = (
    $stateBefore.LabSwitches.Count -gt 0 -or
    $stateBefore.LabIPs.Count -gt 0 -or
    $stateBefore.LabNats.Count -gt 0
)

# ─────────────────────────────────────────────────────────────
# CASO A: YA EXISTEN REDES DEL LABORATORIO -> PREGUNTAR CONSERVAR / ELIMINAR / RECREAR
# ─────────────────────────────────────────────────────────────

if ($labAlreadyExists) {
    Write-Check "Redes del laboratorio" $true "Se identificaron redes de laboratorio existentes."
    Write-Section "2. DETALLE DE REDES DEL LABORATORIO IDENTIFICADAS"
    Show-LabNetworkState $stateBefore

    foreach ($expectedSwitch in @($MgmtSwitchName, $ProviderSwitchName)) {
        if ($stateBefore.LabSwitches.Name -notcontains $expectedSwitch) {
            $warnings.Add("El conmutador '$expectedSwitch' no estaba presente (configuracion parcial detectada).")
        }
    }
    if ($stateBefore.LabNats.Count -eq 0) {
        $warnings.Add("La red NAT '$NatName' no estaba presente aunque existian otros recursos del laboratorio.")
    }

    $choice = "C"
    if (-not $NonInteractive) {
        Write-Host "¿Que deseas hacer con las redes existentes del laboratorio?" -ForegroundColor Cyan
        Write-Host "  [C] Conservar las redes existentes y finalizar sin cambios (por defecto)" -ForegroundColor Green
        Write-Host "  [E] Eliminar unicamente las redes del laboratorio ($NatName, $MgmtSwitchName, $ProviderSwitchName)" -ForegroundColor Yellow
        Write-Host "  [R] Recrear las redes del laboratorio (eliminar y volver a crear)" -ForegroundColor Yellow
        $rawChoice = Read-Host "Elige una opcion [C/E/R] (Enter = C)"
        if ($rawChoice -match '^(e|E)$') { $choice = "E" }
        elseif ($rawChoice -match '^(r|R)$') { $choice = "R" }
        else { $choice = "C" }
    }

    if ($choice -eq "C") {
        $actions.Add("Se identificaron redes existentes del laboratorio ($MgmtSwitchName / $ProviderSwitchName / $NatName).")
        $actions.Add("Decisión del autor: conservar las redes existentes y finalizar sin crear nuevas redes.")
        $outcome = (
            "**Se identificaron redes de laboratorio existentes y se conservaron sin cambios.** " +
            "Se registraron únicamente los detalles de las redes del laboratorio " +
            "(``$MgmtSwitchName``, ``$ProviderSwitchName`` y ``$NatName``) y el script finalizó sin crear nuevas redes."
        )
        if (-not $NoReport) {
            Write-LabNetworkReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
                -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild -ExecutionOutcome $outcome `
                -ModeLabel "REDES EXISTENTES CONSERVADAS / SIN MODIFICACIONES" -LabState $stateBefore `
                -ActionList $actions -WarningList $warnings
        }
        Write-Host "`nRedes del laboratorio conservadas. Finalizado sin cambios." -ForegroundColor Green
        return
    }

    # Avisar si hay VMs conectadas a los switches del laboratorio antes de borrar
    if ($stateBefore.AttachedVms.Count -gt 0) {
        $vmNames = ($stateBefore.AttachedVms.VMName | Select-Object -Unique) -join ", "
        Write-Warning "Atencion: las siguientes VMs tienen adaptadores conectados a las redes del laboratorio: $vmNames"
        $warnings.Add("VMs con adaptadores conectados a los switches del laboratorio al solicitar borrado: $vmNames.")
    }

    $simulateAction = ($whatIfExplicit -and $WhatIf)
    $confirmWord = if ($choice -eq "E") { "ELIMINAR" } else { "RECREAR" }

    if ($simulateAction) {
        Write-Host "`n[SIMULACION -WhatIf] Se simulara la operacion '$confirmWord' sin modificar el host." -ForegroundColor Yellow
    } else {
        Write-Host "`n⛔ OPERACION DESTRUCTIVA SOBRE REDES DEL LABORATORIO ($NatName, $MgmtSwitchName, $ProviderSwitchName)." -ForegroundColor Red
        $typed = Read-Host "Escribe '$confirmWord' para confirmar (cualquier otro texto conserva las redes)"
        if ($typed -ne $confirmWord) {
            Write-Host "Confirmacion cancelada. Se conservan las redes del laboratorio sin cambios." -ForegroundColor Green
            $actions.Add("Operación '$confirmWord' cancelada por el autor; redes existentes conservadas sin cambios.")
            $outcome = (
                "**Operación cancelada por el autor:** se identificaron las redes existentes del laboratorio " +
                "(``$MgmtSwitchName``, ``$ProviderSwitchName`` y ``$NatName``) y se conservaron sin modificaciones."
            )
            if (-not $NoReport) {
                Write-LabNetworkReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
                    -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild -ExecutionOutcome $outcome `
                    -ModeLabel "CANCELADO / REDES EXISTENTES CONSERVADAS" -LabState $stateBefore `
                    -ActionList $actions -WarningList $warnings
            }
            return
        }
    }

    if ($choice -eq "E") {
        Write-Section "3. ELIMINANDO REDES DEL LABORATORIO"
        Remove-LabNetworks -MgmtName $MgmtSwitchName -ProvName $ProviderSwitchName -LabNatName $NatName -Simulate $simulateAction
        $stateAfter = Get-LabNetworkState -MgmtName $MgmtSwitchName -ProvName $ProviderSwitchName -LabNatName $NatName
        Show-LabNetworkState $stateAfter
        $modeLbl = if ($simulateAction) { "SIMULACIÓN ELIMINACIÓN (-WhatIf)" } else { "ELIMINACIÓN CONFIRMADA POR EL AUTOR" }
        $outcome = if ($simulateAction) {
            '**Modo simulación (`-WhatIf`):** se simuló la eliminación de las redes del laboratorio sin modificar el host.'
        } else {
            "**Redes del laboratorio eliminadas por decisión confirmada del autor** (``$NatName``, ``$MgmtSwitchName`` y ``$ProviderSwitchName``)."
        }
        if (-not $NoReport) {
            Write-LabNetworkReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
                -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild -ExecutionOutcome $outcome `
                -ModeLabel $modeLbl -LabState $stateAfter -ActionList $actions -WarningList $warnings
        }
        return
    }

    if ($choice -eq "R") {
        if ($stateBefore.OtherNats.Count -gt 0) {
            Write-Warning "Existe otra red NetNat ajena al laboratorio; no se puede recrear $NatName por el limite de Windows (1 NetNat por host)."
            $warnings.Add("Recreación abortada por existencia de otra red NetNat ajena al laboratorio.")
            $actions.Add("Recreación detenida para evitar conflicto WinNAT; no se eliminaron ni crearon redes.")
            $outcome = '**Recreación detenida:** existe otra red `NetNat` ajena al laboratorio en el host.'
            if (-not $NoReport) {
                Write-LabNetworkReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
                    -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild -ExecutionOutcome $outcome `
                    -ModeLabel "DETENIDO POR CONFLICTO NETNAT" -LabState $stateBefore -ActionList $actions -WarningList $warnings
            }
            return
        }

        Write-Section "3. RECREANDO REDES DEL LABORATORIO"
        Remove-LabNetworks -MgmtName $MgmtSwitchName -ProvName $ProviderSwitchName -LabNatName $NatName -Simulate $simulateAction
        New-LabNetworks -Simulate $simulateAction
        $stateAfter = Get-LabNetworkState -MgmtName $MgmtSwitchName -ProvName $ProviderSwitchName -LabNatName $NatName
        Show-LabNetworkState $stateAfter
        $modeLbl = if ($simulateAction) { "SIMULACIÓN RECREACIÓN (-WhatIf)" } else { "RECREACIÓN CONFIRMADA POR EL AUTOR" }
        $outcome = if ($simulateAction) {
            '**Modo simulación (`-WhatIf`):** se simuló la recreación de las redes del laboratorio sin modificar el host.'
        } else {
            "**Redes del laboratorio recreadas y verificadas** (``$MgmtSwitchName`` ``$MgmtHostIP/$MgmtPrefixLength`` + NAT ``$NatName``, y ``$ProviderSwitchName`` ``$ProviderHostIP/$ProviderPrefixLength``)."
        }
        if (-not $NoReport) {
            Write-LabNetworkReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
                -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild -ExecutionOutcome $outcome `
                -ModeLabel $modeLbl -LabState $stateAfter -ActionList $actions -WarningList $warnings
        }
        return
    }
}

# ─────────────────────────────────────────────────────────────
# CASO B: NO EXISTEN REDES DEL LAB, PERO EXISTE OTRA NETNAT AJENA
# ─────────────────────────────────────────────────────────────

if ($stateBefore.OtherNats.Count -gt 0) {
    Write-Check "Conflicto NetNat" $false "Se detecto otra red NetNat ajena al laboratorio. Windows solo admite una red NetNat interna por host."
    $warnings.Add("Existe $($stateBefore.OtherNats.Count) red(es) NetNat ajena(s) al laboratorio; Windows solo admite una red NetNat interna por host.")
    $actions.Add("Creación abortada por conflicto de límite WinNAT (no se crearon switches ni redes NAT).")

    $outcome = (
        '**Creación detenida por conflicto de red NAT en Windows.** Ya existe una red `NetNat` ajena ' +
        'al laboratorio y Windows solo admite una red NAT interna por host. El script finalizó sin ' +
        'crear nuevas redes.'
    )

    if (-not $NoReport) {
        Write-LabNetworkReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
            -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild -ExecutionOutcome $outcome `
            -ModeLabel "DETENIDO POR CONFLICTO NETNAT / SIN MODIFICACIONES" -LabState $stateBefore `
            -ActionList $actions -WarningList $warnings
    }
    Write-Warning "Finalizado sin crear nuevas redes debido al conflicto de NetNat existente."
    return
}

Write-Check "Verificacion inicial" $true "No existen redes previas del laboratorio ni conflictos NetNat."

# ─────────────────────────────────────────────────────────────
# CASO C: HOST LIMPIO -> CREAR O SIMULAR (INTERACTIVO O -WhatIf)
# ─────────────────────────────────────────────────────────────

$applyChanges = $false
if ($NonInteractive) {
    $applyChanges = (-not $WhatIf)
} elseif ($whatIfExplicit) {
    $applyChanges = (-not $WhatIf)
} else {
    Write-Section "2. CONFIRMACION DE CREACION DE REDES"
    Write-Host "Se crearan los siguientes recursos del laboratorio:" -ForegroundColor Cyan
    Write-Host "  - Switch interno '$MgmtSwitchName' + IP $MgmtHostIP/$MgmtPrefixLength + NAT '$NatName' ($MgmtSubnet)"
    Write-Host "  - Switch interno '$ProviderSwitchName' + IP $ProviderHostIP/$ProviderPrefixLength (sin NAT)`n"
    Write-Host "  [S] Simular sin realizar cambios (por defecto)" -ForegroundColor Yellow
    Write-Host "  [A] Aplicar y crear las redes ahora (requiere confirmacion)" -ForegroundColor Green
    Write-Host "  [C] Cancelar" -ForegroundColor Gray
    $createChoice = Read-Host "Elige una opcion [S/A/C] (Enter = S)"
    if ($createChoice -match '^(c|C)$') {
        Write-Host "Operacion cancelada por el autor." -ForegroundColor Gray
        return
    } elseif ($createChoice -match '^(a|A)$') {
        $confirmCreate = Read-Host "Escribe 'CREAR' para confirmar la creacion de switches, IPs y NAT"
        if ($confirmCreate -eq "CREAR") {
            $applyChanges = $true
        } else {
            Write-Host "Confirmacion no recibida; se ejecuta en modo simulacion sin cambios." -ForegroundColor Yellow
            $applyChanges = $false
        }
    }
}

if (-not $applyChanges) {
    Write-Section "3. SIMULACION (-WhatIf / SIN CAMBIOS)"
    New-LabNetworks -Simulate $true
    foreach ($a in $actions) { Write-Host " - $a" -ForegroundColor Yellow }

    $outcome = (
        '**Modo simulación (sin modificaciones):** no existían redes previas del laboratorio ni ' +
        'conflictos `NetNat`. No se creó ningún recurso en el host.'
    )
    if (-not $NoReport) {
        Write-LabNetworkReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
            -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild -ExecutionOutcome $outcome `
            -ModeLabel "SIMULACIÓN / SIN MODIFICACIONES" -LabState $stateBefore `
            -ActionList $actions -WarningList $warnings
    }
    return
}

Write-Section "3. CREANDO REDES DEL LABORATORIO"
New-LabNetworks -Simulate $false

Write-Section "4. RESUMEN DE REDES DEL LABORATORIO CREADAS"
$stateAfter = Get-LabNetworkState -MgmtName $MgmtSwitchName -ProvName $ProviderSwitchName -LabNatName $NatName
Show-LabNetworkState $stateAfter

$outcome = (
    "**Redes del laboratorio creadas y verificadas correctamente:** switches internos " +
    "``$MgmtSwitchName`` (``$MgmtHostIP/$MgmtPrefixLength`` + NAT ``$NatName`` sobre ``$MgmtSubnet``) y " +
    "``$ProviderSwitchName`` (``$ProviderHostIP/$ProviderPrefixLength``, sin NAT)."
)

if (-not $NoReport) {
    Write-LabNetworkReport -ReportPath $reportFile -ReportDirectory $reportDir -DateIso $dateIso `
        -CpuVendor $cpuVendor -OsCaption $osCaption -OsBuild $osBuild -ExecutionOutcome $outcome `
        -ModeLabel "EJECUCIÓN REAL CONFIRMADA" -LabState $stateAfter `
        -ActionList $actions -WarningList $warnings
}

Write-Host "`nRedes de laboratorio creadas y verificadas correctamente." -ForegroundColor Green
