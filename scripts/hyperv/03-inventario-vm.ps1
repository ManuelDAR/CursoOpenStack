
# ─────────────────────────────────────────────────────────────
# Script:     03-inventario-vm.ps1
# Modulo:     M2-1 - Host Hyper-V
# Fase:       E2a
# Impacto:    [READ-ONLY] Solo lectura
# Uso:        .\03-inventario-vm.ps1
# Requisito:  PowerShell como administrador
#             Modulo Hyper-V
# Ejecuta en: Host de laboratorio Windows
#
# Salida:
# evidencias/m2/
# ─────────────────────────────────────────────────────────────

param(
    [string]$VMName
)

$ErrorActionPreference = "Stop"

# ─────────────────────────────────────────────────────────────
# 1. CONFIGURACION
# ─────────────────────────────────────────────────────────────

$reportDir = Join-Path $PSScriptRoot "..\..\evidencias\m2"

$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

# ─────────────────────────────────────────────────────────────
# 2. FUNCIONES AUXILIARES
# ─────────────────────────────────────────────────────────────

function Add-Report {
    param([string]$Text = "")
    $report.Add($Text)
}

function ConvertTo-MD {
    param($Value)

    if ($null -eq $Value) {
        return "No disponible"
    }

    if ($Value -is [bool]) {
        return [string]$Value
    }

    $text = [string]$Value

    if ([string]::IsNullOrWhiteSpace($text)) {
        return "No disponible"
    }

    return ($text -replace '\|', '\|' -replace "`r?`n", " ")
}

function Add-Table {
    param(
        [string[]]$Headers,
        [object[]]$Rows
    )

    Add-Report ("| " + ($Headers -join " | ") + " |")
    Add-Report ("| " + (($Headers | ForEach-Object { "---" }) -join " | ") + " |")

    if (@($Rows).Count -eq 0) {
        Add-Report ("| " + ((1..$Headers.Count | ForEach-Object { "Sin registros" }) -join " | ") + " |")
    }
    else {
        foreach ($row in $Rows) {
            $cells = @(
                foreach ($cell in $row) {
                    ConvertTo-MD $cell
                }
            )

            Add-Report ("| " + ($cells -join " | ") + " |")
        }
    }

    Add-Report
}

function Format-Bytes {
    param([long]$Bytes)

    if ($Bytes -ge 1TB) {
        return "{0:N2} TB" -f ($Bytes / 1TB)
    }
    elseif ($Bytes -ge 1GB) {
        return "{0:N2} GB" -f ($Bytes / 1GB)
    }
    elseif ($Bytes -ge 1MB) {
        return "{0:N2} MB" -f ($Bytes / 1MB)
    }

    return "$Bytes bytes"
}

# ─────────────────────────────────────────────────────────────
# 3. VALIDACIONES
# ─────────────────────────────────────────────────────────────

Write-Host "`n=== INVENTARIO DE MAQUINA VIRTUAL ===" -ForegroundColor Cyan

Import-Module Hyper-V

if (-not $VMName) {
    $VMName = Read-Host "Introduce el nombre de la maquina virtual"
}

try {
    $vm = Get-VM -Name $VMName -ErrorAction Stop
}
catch {
    throw "No se encontro la VM '$VMName'. Verifica el nombre."
}

if (-not (Test-Path $reportDir)) {
    New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
}

$reportFile = Join-Path $reportDir "local-${timestamp}_inventario-VM-$($vm.Name).md"

$report = [System.Collections.Generic.List[string]]::new()

Write-Host "VM encontrada: $($vm.Name)" -ForegroundColor Green

# ─────────────────────────────────────────────────────────────
# 4. RECOPILACION DE INFORMACION
# ─────────────────────────────────────────────────────────────

Write-Host "Recopilando configuracion..." -ForegroundColor Yellow

$os = Get-ComputerInfo

$memory = Get-VMMemory -VMName $vm.Name
$processor = Get-VMProcessor -VMName $vm.Name
$networkAdapters = @(Get-VMNetworkAdapter -VMName $vm.Name)
$hardDisks = @(Get-VMHardDiskDrive -VMName $vm.Name)
$dvdDrives = @(Get-VMDvdDrive -VMName $vm.Name)
$integrationServices = @(Get-VMIntegrationService -VMName $vm.Name)
$snapshots = @(Get-VMSnapshot -VMName $vm.Name)

$firmware = $null

if ($vm.Generation -eq 2) {
    $firmware = Get-VMFirmware -VMName $vm.Name
}

# ─────────────────────────────────────────────────────────────
# 5. IDENTIFICACION DE LA VM
# ─────────────────────────────────────────────────────────────

Add-Report "# Inventario tecnico de maquina virtual"
Add-Report

Add-Report "**Proyecto:** CursoOpenStack"
Add-Report "**Modulo:** M2-1 - Host Hyper-V"
Add-Report "**Fase:** E2a"
Add-Report "**Fecha de captura:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Add-Report "**Host:** $($vm.ComputerName)"
Add-Report "**VM:** $($vm.Name)"
Add-Report "**Impacto:** READ-ONLY"
Add-Report

Add-Report "## 1. Identificacion general"

Add-Table @("Propiedad", "Valor") @(
    @("Nombre", $vm.Name),
    @("Estado", $vm.State),
    @("Generacion", $vm.Generation),
    @("Version de configuracion", $vm.Version),
    @("Ruta de configuracion", $vm.ConfigurationLocation),
    @("Ruta de checkpoints", $vm.CheckpointFileLocation),
    @("Sistema operativo del host", $os.WindowsProductName),
    @("Build del host", $os.OsBuildNumber)
)

# ─────────────────────────────────────────────────────────────
# 6. MEMORIA
# ─────────────────────────────────────────────────────────────

Add-Report "## 2. Memoria RAM"

Add-Table @("Propiedad", "Valor") @(
    @("Memoria de inicio", (Format-Bytes $memory.Startup)),
    @("Memoria dinamica habilitada", $memory.DynamicMemoryEnabled),
    @("Memoria minima", (Format-Bytes $memory.Minimum)),
    @("Memoria maxima", (Format-Bytes $memory.Maximum)),
    @("Buffer de memoria", "$($memory.Buffer)%"),
    @("Prioridad de memoria", $memory.Priority)
)

# ─────────────────────────────────────────────────────────────
# 7. PROCESADOR
# ─────────────────────────────────────────────────────────────

Add-Report "## 3. Procesador virtual"

Add-Table @("Propiedad", "Valor") @(
    @("Procesadores virtuales", $processor.Count),
    @("Virtualizacion anidada", $processor.ExposeVirtualizationExtensions),
    @("Compatibilidad de migracion", $processor.CompatibilityForMigrationEnabled),
    @("Compatibilidad con SO antiguos", $processor.CompatibilityForOlderOperatingSystemsEnabled),
    @("Limite de CPU", "$($processor.Maximum)%"),
    @("Reserva de CPU", "$($processor.Reserve)%"),
    @("Peso relativo", $processor.RelativeWeight)
)

# ─────────────────────────────────────────────────────────────
# 8. DISCOS DUROS
# ─────────────────────────────────────────────────────────────

Add-Report "## 4. Discos virtuales adjuntos"

$diskRows = @(
    foreach ($disk in $hardDisks) {

        $vhd = $null

        try {
            $vhd = Get-VHD -Path $disk.Path -ErrorAction Stop
            $format = $vhd.VhdFormat
            $type = $vhd.VhdType
            $virtualSize = Format-Bytes $vhd.Size
            $fileSize = Format-Bytes $vhd.FileSize
        }
        catch {
            $format = "No disponible"
            $type = "No disponible"
            $virtualSize = "No disponible"
            $fileSize = "No disponible"
        }

        @(
            $disk.ControllerType
            $disk.ControllerNumber
            $disk.ControllerLocation
            $disk.Path
            $format
            $type
            $virtualSize
            $fileSize
        )
    }
)

Add-Table @(
    "Controlador",
    "Numero",
    "Ubicacion",
    "Ruta",
    "Formato",
    "Tipo",
    "Capacidad virtual",
    "Tamano archivo"
) $diskRows

# ─────────────────────────────────────────────────────────────
# 9. UNIDADES OPTICAS
# ─────────────────────────────────────────────────────────────

Add-Report "## 5. Unidades opticas"

$dvdRows = @(
    foreach ($dvd in $dvdDrives) {
        @(
            $dvd.ControllerType
            $dvd.ControllerNumber
            $dvd.ControllerLocation
            $dvd.Path
        )
    }
)

Add-Table @(
    "Controlador",
    "Numero",
    "Ubicacion",
    "ISO adjunta"
) $dvdRows

# ─────────────────────────────────────────────────────────────
# 10. REDES Y ADAPTADORES
# ─────────────────────────────────────────────────────────────

Add-Report "## 6. Adaptadores de red"

$networkRows = @(
    foreach ($adapter in $networkAdapters) {

        $vlanMode = "No configurado"
        $vlanId = "No configurado"

        if ($adapter.VlanSetting) {
            $vlanMode = $adapter.VlanSetting.OperationMode
            $vlanId = $adapter.VlanSetting.AccessVlanId

            if ($vlanMode -eq "Trunk") {
                $vlanId = $adapter.VlanSetting.AllowedVlanIdList
            }
        }

        @(
            $adapter.Name
            $adapter.SwitchName
            $adapter.Status
            $adapter.MacAddress
            $adapter.DynamicMacAddressEnabled
            $adapter.MacAddressSpoofing
            $vlanMode
            $vlanId
            ($adapter.IPAddresses -join ", ")
        )
    }
)

Add-Table @(
    "Adaptador",
    "Switch virtual",
    "Estado",
    "Direccion MAC",
    "MAC dinamica",
    "MAC Spoofing",
    "Modo VLAN",
    "VLAN ID",
    "Direcciones IP reportadas"
) $networkRows

# ─────────────────────────────────────────────────────────────
# 11. FIRMWARE Y SEGURIDAD
# ─────────────────────────────────────────────────────────────

Add-Report "## 7. Firmware y seguridad"

if ($firmware) {

    $secureBoot = $firmware.SecureBoot

    Add-Table @("Propiedad", "Valor") @(
        @("Tipo de firmware", "UEFI"),
        @("Secure Boot", $secureBoot),
        @("Plantilla Secure Boot", $firmware.SecureBootTemplate),
        @("Orden de arranque", ($firmware.BootOrder | ForEach-Object { $_.BootType }) -join ", ")
    )

} else {

    Add-Report "VM de generacion 1: utiliza BIOS virtual tradicional."
    Add-Report
}

# ─────────────────────────────────────────────────────────────
# 12. SERVICIOS DE INTEGRACION
# ─────────────────────────────────────────────────────────────

Add-Report "## 8. Servicios de integracion Hyper-V"

$integrationRows = @(
    foreach ($service in $integrationServices) {
        @(
            $service.Name
            $service.Enabled
            $service.PrimaryStatusDescription
            $service.SecondaryStatusDescription
        )
    }
)

Add-Table @(
    "Servicio",
    "Habilitado",
    "Estado principal",
    "Estado secundario"
) $integrationRows


# ─────────────────────────────────────────────────────────────
# 13. CONFIGURACION Y PUNTOS DE CONTROL
# ─────────────────────────────────────────────────────────────

Add-Report "## 9. Configuracion y puntos de control (Checkpoints)"

# Configuracion general de checkpoints
$checkpointRows = @(
    @("Tipo de checkpoint", $vm.CheckpointType),
    @("Checkpoint habilitado", ($vm.CheckpointType -ne "Disabled")),
    @("Ruta de checkpoints", $vm.SnapshotFileLocation)
)

Add-Table @("Propiedad", "Valor") $checkpointRows

# Obtener checkpoints existentes
$snapshots = @(Get-VMSnapshot -VMName $vm.Name)

Add-Report "### 9.1 Puntos de control existentes"

if ($snapshots.Count -gt 0) {

    $snapshotRows = @(
        foreach ($snapshot in $snapshots) {

            @(
                $snapshot.Name
                $snapshot.Id
                $snapshot.CreationTime
                $snapshot.SnapshotType
                $snapshot.State
            )
        }
    )

    Add-Table @(
        "Nombre"
        "ID"
        "Fecha de creacion"
        "Tipo"
        "Estado"
    ) $snapshotRows

} else {

    Add-Report "No existen puntos de control registrados para esta VM."
    Add-Report
}

# Informacion adicional de checkpoints
Add-Report "### 9.2 Resumen de puntos de control"

Add-Table @("Indicador", "Resultado") @(
    @("Total de checkpoints", $snapshots.Count),
    @("Checkpoint mas reciente", $(if ($snapshots.Count -gt 0) {
        ($snapshots | Sort-Object CreationTime -Descending |
            Select-Object -First 1).Name
    } else {
        "Ninguno"
    })),
    @("Fecha del ultimo checkpoint", $(if ($snapshots.Count -gt 0) {
        ($snapshots | Sort-Object CreationTime -Descending |
            Select-Object -First 1).CreationTime
    } else {
        "N/A"
    }))
)

# ─────────────────────────────────────────────────────────────
# 14. CONFIGURACION ADICIONAL
# ─────────────────────────────────────────────────────────────

Add-Report "## 10. Configuracion adicional"

Add-Table @("Propiedad", "Valor") @(
    @("Accion de inicio automatico", $vm.AutomaticStartAction),
    @("Retraso de inicio", $vm.AutomaticStartDelay),
    @("Accion de apagado automatico", $vm.AutomaticStopAction),
    @("Estado de checkpoints", $vm.CheckpointType),
    @("Proteccion de checkpoints", $vm.Protection),
    @("Ruta de memoria inteligente", $vm.SmartPagingFilePath)
)

# ─────────────────────────────────────────────────────────────
# 15. RESUMEN
# ─────────────────────────────────────────────────────────────

Add-Report "## 11. Resumen de recursos"

Add-Table @("Recurso", "Cantidad / Estado") @(
    @("Procesadores virtuales", $processor.Count),
    @("Memoria inicial", (Format-Bytes $memory.Startup)),
    @("Discos virtuales", $hardDisks.Count),
    @("Unidades opticas", $dvdDrives.Count),
    @("Adaptadores de red", $networkAdapters.Count),
    @("Checkpoints", $snapshots.Count),
    @("Virtualizacion anidada", $processor.ExposeVirtualizationExtensions)
    @("Tipo de checkpoint", $vm.CheckpointType),
    @("Total de checkpoints", $snapshots.Count)
)

Add-Report
Add-Report "---"
Add-Report "*Informe generado automaticamente por 03-inventario-vm.ps1*"
Add-Report "*Este script no modifica la configuracion de la maquina virtual.*"

# ─────────────────────────────────────────────────────────────
# 16. GUARDAR INFORME
# ─────────────────────────────────────────────────────────────

$report | Set-Content -Path $reportFile -Encoding UTF8

Write-Host "`n============================================================" -ForegroundColor DarkGray
Write-Host " INVENTARIO COMPLETADO" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor DarkGray

Write-Host "VM: $($vm.Name)"
Write-Host "Procesadores: $($processor.Count)"
Write-Host "Memoria: $(Format-Bytes $memory.Startup)"
Write-Host "Discos: $($hardDisks.Count)"
Write-Host "Adaptadores: $($networkAdapters.Count)"
Write-Host "Virtualizacion anidada: $($processor.ExposeVirtualizationExtensions)"

Write-Host "`nInforme guardado en:" -ForegroundColor Cyan
Write-Host $reportFile -ForegroundColor Green

Write-Host "`nVerificacion finalizada. No se modifico la VM." -ForegroundColor Cyan
