# M2-1 · Host Hyper-V: preparación y verificación (Fase E2a)

> 🟦 **Estado: propuesto (listo para ejecutar).** Este módulo prepara un **host de laboratorio
> Windows con Hyper-V** para alojar la máquina virtual del **Perfil A (todo en uno)** con Cinder y
> Swift sobre **OpenStack 2024.1 Caracal**. Ningún comando se ha ejecutado todavía en el entorno de
> laboratorio: todas las salidas son patrones ilustrativos y cada ejecución real debe archivarse en
> `evidencias/m2/` siguiendo [evidencias/m2/README.md](../../evidencias/m2/README.md).

> **Reglas obligatorias de este módulo:**
> - Cada bloque indica **dónde se ejecuta** (host Windows o VM Linux), **privilegios** necesarios y
>   **reversión**.
> - Todo paso destructivo o que modifica el host lleva la marca **⛔ PIDE CONFIRMACIÓN AL AUTOR**.
> - Consulta requisitos genéricos de hardware y versiones en
>   [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-caracal-20241).

---

## A.1 Comprobaciones iniciales de solo lectura

> **Se ejecuta en:** host Windows · **Privilegios:** PowerShell como administrador (necesario para
> consultar `Get-VM`, `Get-VMSwitch` y `Get-NetNat`) · **Impacto:** solo lectura, no modifica nada.

Puedes ejecutar el script [01-verificar-host.ps1](../../scripts/hyperv/01-verificar-host.ps1) o
lanzar las comprobaciones manualmente:

```powershell
# 🟦 PROPUESTO — solo lectura
# 1. Versión de Windows
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsBuildNumber

# 2. Estado de Hyper-V y virtualización en firmware (BIOS/UEFI)
Get-ComputerInfo | Select-Object HyperVRequirementVirtualizationFirmwareEnabled, HyperVisorPresent
systeminfo | Select-String "Hyper-V"

# 3. Versiones de configuración de VM soportadas y VMs existentes
Get-VMHostSupportedVersion
Get-VM | Select-Object Name, Version, State

# 4. Conmutadores virtuales y redes NAT existentes (crítico antes de crear NAT)
Get-VMSwitch | Select-Object Name, SwitchType
Get-NetNat | Select-Object Name, InternalIPInterfaceAddressPrefix
```

**Qué debes verificar en la salida (evidencia: `evidencias/m2/`):**

- **Almacenamiento / neutralidad de hardware:** el host de laboratorio puede ser **Intel** o
  **AMD** y puede cambiar entre ejecuciones. Ninguna comprobación exige un fabricante concreto ni
  un modelo de equipo; registra siempre **«host de laboratorio (Intel)»** o **«host de laboratorio
  (AMD)»** en las evidencias.
- `HyperVisorPresent` es `True` (o la virtualización en firmware aparece habilitada).
- Versiones de configuración soportadas: para virtualización anidada, la documentación oficial de
  Microsoft exige **≥ 9.3** (Windows 11 / Windows Server 2022+) en procesadores **AMD**, o
  **≥ 8.0** (Windows 10 / Windows Server 2016+) en procesadores **Intel**.
- **Salida de `Get-NetNat`:** comprueba si ya existe alguna red NAT activa antes de crear nada (ver
  §A.2).
- **Evidencia archivada:** [`2026-12-23_m2-1_host-hyperv_host-windows.md`](../../evidencias/m2/2026-12-23_m2-1_host-hyperv_host-windows.md).

---

## A.2 Advertencia sobre redes NAT en Windows (`New-NetNat`)

Según la documentación oficial de Microsoft ([Set up a NAT network](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/setup-nat-network),
consultada el 2026-12-22):

> **Limitación oficial de WinNAT:** Windows admite **una única red NAT (`NetNat`) interna por
> host**. Intentar crear una segunda red NAT cuando ya existe otra (por ejemplo, creada por Docker
> Desktop, contenedores de Windows, WSL o un laboratorio previo) puede fallar o dejar el subsistema
> de red en estado inconsistente.

**Comprobación previa obligatoria:** ejecuta `Get-NetNat` antes de lanzar `New-NetNat`.

- Si `Get-NetNat` **no devuelve nada**, puedes crear `lab-nat` en §A.3 con tranquilidad.
- Si `Get-NetNat` **ya muestra una red NAT activa**, **no** crees una segunda red NAT. Evalúa
  reutilizar el prefijo de esa red existente (si pertenece a otro laboratorio tuyo) o documenta el
  conflicto antes de continuar.

---

## A.3 Conmutadores virtuales y red NAT del laboratorio

No utilices el *Default Switch* de Hyper-V porque su subred y puerta de enlace cambian entre
reinicios y rompen el inventario de Kolla-Ansible. Crea dos conmutadores internos propios:

| Conmutador | Tipo | Subred de ejemplo | Propósito |
|---|---|---|---|
| `lab-mgmt` | `Internal` + NAT | `172.16.10.0/24` | NIC1 de la VM: gestión, API, túnel, almacenamiento y salida controlada a Internet |
| `lab-provider` | `Internal` (sin NAT) | `172.16.30.0/24` | NIC2 de la VM (`br-ex`, sin IP dentro de la VM): red externa plana (`flat`) para IP flotantes alcanzables desde Windows |

> **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de ejecutar los comandos siguientes: crean conmutadores
> virtuales, direcciones IP en adaptadores `vEthernet` del host y una regla NAT del sistema.

> **Se ejecuta en:** host Windows · **Privilegios:** PowerShell como administrador · **Reversión:**
> `Remove-NetNat -Name "lab-nat"`, `Remove-VMSwitch -Name "lab-mgmt"` y
> `Remove-VMSwitch -Name "lab-provider"`.

```powershell
# 🟦 PROPUESTO — verificar antes que Get-NetNat esté vacío
New-VMSwitch -Name "lab-mgmt" -SwitchType Internal
New-VMSwitch -Name "lab-provider" -SwitchType Internal

# Asignar puerta de enlace en el adaptador del host para lab-mgmt y crear NAT
$ifMgmt = (Get-NetAdapter -Name "vEthernet (lab-mgmt)").ifIndex
New-NetIPAddress -IPAddress "172.16.10.1" -PrefixLength 24 -InterfaceIndex $ifMgmt
New-NetNat -Name "lab-nat" -InternalIPInterfaceAddressPrefix "172.16.10.0/24"

# Asignar IP en el adaptador del host para lab-provider (sin NAT; alcanza IP flotantes)
$ifProv = (Get-NetAdapter -Name "vEthernet (lab-provider)").ifIndex
New-NetIPAddress -IPAddress "172.16.30.1" -PrefixLength 24 -InterfaceIndex $ifProv
```

---

## A.4 Diseño de la VM del Perfil A (estimación a validar)

Partiendo de los mínimos de la [guía rápida de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html)
(**8 GB de RAM, 40 GB de disco libre y 2 NIC**), un despliegue todo en uno que incluye **Cinder
(LVM)** y **Swift (objetos)** además de Keystone, Nova, Neutron, Glance, Horizon, MariaDB,
RabbitMQ, Memcached y Placement requiere mayor margen de memoria y discos separados para los
servicios de almacenamiento. Todas las cifras recomendadas son **estimaciones a validar** con
medición real en E2a:

| Elemento | Mínimo (Kolla 2024.1) | Recomendado Perfil A (estimación a validar) | Justificación |
|---|---|---|---|
| **vCPU y RAM** | 8 GB RAM (sin cifra fija de vCPU) | **6–8 vCPU y 16–20 GB RAM** (memoria estática) | El mínimo de 8 GB apenas cubre los contenedores base sin dejar margen para Swift, Cinder ni instancias invitadas dentro de Nova; 16–20 GB evita *swap* y fallos por falta de memoria |
| **Disco del sistema (SO)** | 40 GB libres | **80–100 GB** (VHDX) | Sistema operativo Linux, imágenes de contenedores Docker (~15–25 GB), registros y caché de imágenes de Glance |
| **Disco para Cinder** | No incluido en el mínimo básico | **40–60 GB** (VHDX fijo recomendado) | Disco virtual dedicado para el PV y grupo de volúmenes LVM `cinder-volumes` |
| **Discos para Swift** | No incluido en el mínimo básico | **3 VHDX dedicados** (3 réplicas; tamaño como parámetro configurable, p. ej. **10–20 GB** cada uno) | Decisión adoptada en [Requisitos y versiones §1](../00-requisitos-y-versiones.md#opciones-de-dispositivos-y-réplicas-para-swift-en-un-solo-nodo-de-almacenamiento) (Swift usa XFS con partición `KOLLA_SWIFT_DATA`, **no** LVM) |
| **NIC1** | 1.ª interfaz de red | Conectada a **`lab-mgmt`** (IP estática parametrizable `<IP_VM>/24`, p. ej. `172.16.10.2/24` en el entorno actual) | Gestión, API, túneles VXLAN, almacenamiento interno y salida a Internet vía NAT |
| **NIC2** | 2.ª interfaz de red | Conectada a **`lab-provider`** (**activa y sin IP**) | Interfaz dedicada a `br-ex` para red externa plana (`flat`) e IP flotantes |

> **Regla de recursos del host:** deja siempre memoria RAM, núcleos y espacio en disco libres para
> el sistema operativo Windows del host de laboratorio, y **no ejecutes el laboratorio a la vez que
> otras cargas pesadas**.

---

## A.5 Creación y configuración de la VM (Generación 2, anidación y red)

Puedes automatizar esta sección en modo simulación primero con
[02-crear-vms-lab.ps1](../../scripts/hyperv/02-crear-vms-lab.ps1) (que usa `-WhatIf` por defecto y
recibe ruta, memoria, vCPU, `-SwiftDiskCount 3` y `-SwiftDiskSizeGB` como parámetros). Tras crear
la VM, puedes inspeccionar su estado en solo lectura con
[03-inventario-vm.ps1](../../scripts/hyperv/03-inventario-vm.ps1) *(pendiente de refactorización de
seguridad y ruta relativa según la revisión de [`scripts/README.md`](../../scripts/README.md))*.
Evidencia archivada del inventario de la VM:
[`2026-12-23_m2-1_inventario-vm_host-windows.md`](../../evidencias/m2/2026-12-23_m2-1_inventario-vm_host-windows.md).
Consulta también las **evidencias pendientes del host Windows** (conmutadores, IPs `vEthernet`,
`Get-NetNat` y salida directa de anidación/MAC/hora) en
[`evidencias/m2/README.md`](../../evidencias/m2/README.md#2-evidencias-pendientes-en-el-host-windows-m2-1).

### Decisiones de configuración de la VM

- **Generación 2 (UEFI):** estándar moderno para invitados Linux en Hyper-V.
- **Arranque seguro (*Secure Boot*):** **desactivado (`Off`)** por defecto en este laboratorio para
  evitar bloqueos con imágenes desechables o módulos firmados; alternativa válida si prefieres
  mantenerlo activo: `-EnableSecureBoot On -SecureBootTemplate "MicrosoftUEFICertificateAuthority"`.
- **Memoria estática (`-DynamicMemoryEnabled $false`):** obligatoria con virtualización anidada; la
  documentación oficial de Microsoft advierte que con virtualización anidada la memoria dinámica no
  fluctúa en tiempo de ejecución y el redimensionado en caliente falla.
- **Virtualización anidada (`-ExposeVirtualizationExtensions $true`):** debe configurarse **con la
  VM apagada**. Recuerda que Microsoft solo soporta oficialmente Hyper-V dentro de Hyper-V; KVM
  anidado es un entorno no soportado oficialmente que debes demostrar en el laboratorio M2-1-01.
- **Suplantación de direcciones MAC (`-MacAddressSpoofing On`):** obligatoria en **ambas NIC** para
  que las tramas con MAC virtual generadas por las instancias de Nova atraviesen el conmutador de
  Hyper-V.

> **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de crear la VM, crear o adjuntar discos VHDX o actualizar
> la versión de una VM existente (`Update-VMVersion`, operación irreversible sin degradación
> sencilla).

> **Se ejecuta en:** host Windows · **Privilegios:** PowerShell como administrador · **Reversión:**
> `Stop-VM -Name <vm> -Force; Remove-VM -Name <vm> -Force` y borrado manual de los archivos `.vhdx`
> creados en `<ruta-vms>`.

```powershell
# 🟦 PROPUESTO — ejemplo manual equivalente al script 02-crear-vms-lab.ps1
$VmName = "lab-aio"
$VmPath = "<ruta-elegida-por-el-autor>"

New-VM -Name $VmName -Generation 2 -Path $VmPath -MemoryStartupBytes 16GB -SwitchName "lab-mgmt"
Set-VMFirmware -VMName $VmName -EnableSecureBoot Off
Set-VMMemory -VMName $VmName -StartupBytes 16GB -DynamicMemoryEnabled $false
Set-VMProcessor -VMName $VmName -Count 6 -ExposeVirtualizationExtensions $true

# Segunda NIC (red externa/proveedor) y MAC address spoofing en ambas NIC
Add-VMNetworkAdapter -VMName $VmName -SwitchName "lab-provider"
Set-VMNetworkAdapter -VMName $VmName -MacAddressSpoofing On

# Discos virtuales (SO + Cinder + 3 discos dedicados para Swift, 3 réplicas)
# ⛔ PIDE CONFIRMACIÓN AL AUTOR antes de reservar espacio en disco
New-VHD -Path "$VmPath\$VmName\os.vhdx" -SizeBytes 100GB -Dynamic
Add-VMHardDiskDrive -VMName $VmName -Path "$VmPath\$VmName\os.vhdx"

New-VHD -Path "$VmPath\$VmName\cinder.vhdx" -SizeBytes 50GB -Fixed
Add-VMHardDiskDrive -VMName $VmName -Path "$VmPath\$VmName\cinder.vhdx"

# 3 discos dedicados para Swift (tamaño configurable; ajusta $SwiftDiskSizeGB según espacio disponible)
$SwiftDiskSizeGB = 15
0..2 | ForEach-Object {
    $p = "$VmPath\$VmName\swift-d$_.vhdx"
    New-VHD -Path $p -SizeBytes ($SwiftDiskSizeGB * 1GB) -Dynamic
    Add-VMHardDiskDrive -VMName $VmName -Path $p
}

# Solo si reutilizas una VM heredada con versión inferior a 9.3 (⛔ PIDE CONFIRMACIÓN AL AUTOR; VM apagada)
# Update-VMVersion -Name $VmName
```

---

## A.6 Sincronización horaria (evitar deriva para Galera y RabbitMQ)

MariaDB/Galera y RabbitMQ son muy sensibles a saltos o derivas del reloj del sistema. Cuando un
invitado Linux en Hyper-V ejecuta su propio cliente NTP (**`chrony`**) al mismo tiempo que está
activo el servicio de integración **Time Synchronization** de Hyper-V, ambos mecanismos intentan
corregir el reloj a la vez y pueden provocar oscilaciones o saltos bruscos.

**Recomendación contrastada (2026-12-22):** desactiva el servicio de integración *Time
Synchronization* de Hyper-V en la VM y deja que **`chrony`** dentro de Ubuntu gestione el reloj
(asegurando `makestep` en `/etc/chrony/chrony.conf` para recuperar la hora tras pausas o apagados).

> **Se ejecuta en:** host Windows · **Privilegios:** PowerShell como administrador · **Reversión:**
> `Enable-VMIntegrationService -VMName $VmName -Name "Time Synchronization"`.

```powershell
# 🟦 PROPUESTO — verificar nombre localizado del servicio si Windows está en español
Get-VMIntegrationService -VMName "lab-aio"
Disable-VMIntegrationService -VMName "lab-aio" -Name "Time Synchronization"
# Nota: en Windows en español el nombre del servicio puede ser "Sincronización de hora";
# comprueba primero la salida de Get-VMIntegrationService.
```

---

## A.7 Política de puntos de control (*checkpoints*)

Según la documentación oficial de Microsoft sobre virtualización anidada (consultada el
2026-12-22), **los puntos de control en ejecución y el estado guardado (*save state*) no están
soportados o fallan** cuando la virtualización anidada está activa.

- **Política obligatoria del laboratorio:** crea puntos de control **únicamente con la VM
  completamente apagada** (`Stop-VM` desde dentro de Ubuntu con `sudo poweroff`), justo antes de
  ejecutar `kolla-ansible deploy`.
- **⚠️ Verificación pendiente en ejecución:** valida en E2a que crear y restaurar un punto de
  control con la VM apagada funciona correctamente en tu host con `ExposeVirtualizationExtensions`
  habilitado, y documenta el resultado en `evidencias/m2/`.
- **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de restaurar un punto de control (`Restore-VMSnapshot`),
  ya que descarta de forma irreversible todos los cambios realizados en el disco después de la
  captura.

---

## A.8 Energía y antivirus (recomendaciones opcionales)

Estas dos medidas son **recomendaciones opcionales**, nunca obligatorias:

- **Energía del host:** evita que Windows entre en suspensión o hibernación mientras corre
  `kolla-ansible pull` o `deploy`, ya que cortar la red o pausar la VM interrumpe el despliegue. Al
  finalizar, restaura tu plan de energía habitual.
- **Antivirus:** no excluyas carpetas de archivos `.vhdx` salvo decisión expresa tuya.

---

## Laboratorio M2-1-01 · Verificación obligatoria de KVM anidado

> 🟨 **Parcial (comprobaciones de kernel archivadas; falta arranque QEMU con `-accel kvm`).** Se
> ejecuta tras instalar Ubuntu en la VM (antes de continuar con M2-2).

Para evitar duplicación entre guías, **todos los comandos exactos** (verificación de CPU,
`/dev/kvm`, `lsmod`, `kvm-ok` y arranque de CirrOS con QEMU forzando `-accel kvm`) viven
únicamente en la ficha del laboratorio:
**[Lab M2-1-01 · Verificación obligatoria de KVM anidado](../../labs/m2-entorno/m2-1-01-verificacion-kvm-anidado/README.md)**.

**Resultado esperado para superar la puerta bloqueante:**

- Extensión de CPU y módulo de kernel activos en cualquiera de las dos variantes:
  - **Host de laboratorio (Intel):** `Virtualization: VT-x`, `vmx` en `/proc/cpuinfo` (`> 0`) y
    módulos `kvm` + `kvm_intel`.
  - **Host de laboratorio (AMD):** `Virtualization: AMD-V`, `svm` en `/proc/cpuinfo` (`> 0`) y
    módulos `kvm` + `kvm_amd`.
- `/dev/kvm` presente (`root:kvm`) y `kvm-ok` confirmando `KVM acceleration can be used`
  (evidencia archivada:
  [`2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`](../../evidencias/m2/2026-12-23_m2-1-01_kvm-anidado_lab-aio.md)).
- Arranque de CirrOS 0.6.2 con `qemu-system-x86_64 -accel kvm` (sin retroceso a TCG), `info kvm` →
  `kvm support: enabled` e `info accelerators` → `[kvm]` (evidencia pendiente:
  `<AAAA-MM-DD>_m2-1-01_arranque-qemu-kvm_lab-aio.md`).

Sin completar ambas partes y archivar sus evidencias en `evidencias/m2/`, **no despliegues
OpenStack**.

---

## Referencias

- [Requisitos y versiones](../00-requisitos-y-versiones.md) — tabla «Versión ↔ requisitos» y comparativa Swift
- [Microsoft — Enable nested virtualization](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/enable-nested-virtualization)
- [Microsoft — Set up a NAT network](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/setup-nat-network)
- [Microsoft — Checkpoints](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/checkpoints)
- [Kolla-Ansible 2024.1 — quickstart](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html)

---

**Anterior:** [M1 · Visión general de OpenStack](../01-fundamentos/m1-vision-general-de-openstack.md) ·
**Siguiente:** [M2-2 · Todo en uno sobre Hyper-V](m2-2-aio-hyperv.md)
