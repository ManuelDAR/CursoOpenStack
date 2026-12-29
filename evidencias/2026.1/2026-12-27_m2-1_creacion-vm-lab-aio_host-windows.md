# Evidencia: M2-1 · Creación de VM del laboratorio (`00-os-ubuntu2604-aio`)

| Campo | Valor |
| --- | --- |
| **Fecha** | 2026-12-27 |
| **Nodo / Entorno** | Host de laboratorio (Intel) · nombre de equipo [valor enmascarado por el script] |
| **Módulo / Laboratorio** | M2-1 · §A.5 Creación y configuración de la VM Perfil A |
| **Tipo de captura** | En ejecución (`scripts/hyperv/02-crear-vms-lab.ps1`, EJECUCIÓN REAL CONFIRMADA) |
| **Usuario / Privilegios** | [valor enmascarado por el script] · PowerShell administrador |
| **Comando(s)** | `.\scripts\hyperv\02-crear-vms-lab.ps1 -VmName 00-os-ubuntu2604-aio -MemoryGB 32 -CpuCount 10 -OsDiskMode DeferCloudInit` |
| **Versión relevante** | Microsoft Windows 11 Pro (build 26300) · OpenStack 2026.1 Gazpacho |

## 1. Resultado

**VM `00-os-ubuntu2604-aio` creada y verificada correctamente** para OpenStack 2026.1 Gazpacho (32 GB RAM estática, 10 vCPU, modo disco OS: `DeferCloudInit`, Cinder 256 GB).

## 2. Parámetros elegidos

| Parámetro | Valor |
| --- | --- |
| Nombre de VM | 00-os-ubuntu2604-aio |
| Ruta base de VMs | C:\Hyper-V\VirtualMachines |
| Memoria RAM estática | 32 GB |
| vCPU | 10 |
| Modo de disco SO | Sin disco OS todavía (ranura libre para adjuntar/exponer disco cloud-init posteriormente) |
| ISO adjunta (DVD) | Ninguna |
| Disco Cinder (`cinder.vhdx`) | 256 GB (fijo) |
| Discos Swift opcionales | 0 disco(s) de 15 GB |
| Switches / NAT | lab-mgmt (172.16.10.0/24, NAT lab-nat) y lab-provider (sin NAT) |

## 3. Acciones realizadas o simuladas

- Switch 'lab-mgmt' ya existente: reutilizado.
- Switch 'lab-provider' ya existente: reutilizado.
- Red NAT 'lab-nat' ya existente: reutilizada.
- VM '00-os-ubuntu2604-aio' Gen 2 creada (Secure Boot Off, 32 GB RAM estática, 10 vCPU, anidación activa, MAC Spoofing On, Time Sync desactivado).
- Disco OS omitido por elección del autor (ranura libre para adjuntar/exponer disco cloud-init posteriormente).
- Disco Cinder creado y adjuntado: cinder.vhdx (256 GB fijo).

## 4. Pasos posteriores para adjuntar/exponer el disco cloud-init

Al haber dejado la ranura de disco de sistema libre, adjunta tu disco VHDX de Ubuntu 24.04 cloud-init (y opcionalmente `seed.iso`) con la VM apagada:

```powershell
# 1. (Opcional) Redimensionar tu copia VHDX cloud-init antes de adjuntarla
Resize-VHD -Path '<ruta-a-tu-os-cloudimg.vhdx>' -SizeBytes 256GB
# 2. Adjuntar el disco OS y fijarlo como primer dispositivo de arranque UEFI
$osDrive = Add-VMHardDiskDrive -VMName '00-os-ubuntu2604-aio' -Path '<ruta-a-tu-os-cloudimg.vhdx>' -Passthru
Set-VMFirmware -VMName '00-os-ubuntu2604-aio' -FirstBootDevice $osDrive
# 3. (Opcional) Adjuntar seed.iso (CIDATA) para cloud-init
Add-VMDvdDrive -VMName '00-os-ubuntu2604-aio' -Path '<ruta-a-tu-seed.iso>'
```

## 5. Verificación posterior de la VM

| Propiedad | Valor verificado |
| --- | --- |
| Nombre / Estado | 00-os-ubuntu2604-aio / Off |
| Generación / Versión | Gen 2 / v12.0 |
| RAM inicial / Dinámica | 32 GB / Dynamic=False |
| vCPU / Anidación | 10 / ExposeVirtualizationExtensions=True |
| NICs / MAC Spoofing, System.Object[] | No disponible |
| Discos adjuntos | 1 archivo(s):  |
| Unidades DVD / ISO | 0 unidad(es):  |
| Time Synchronization Hyper-V | Enabled=False |

## 6. Advertencias

No se detectaron advertencias.

## Interpretación

- **Creación de la VM Perfil A verificada (🟩 Verificado):** `02-crear-vms-lab.ps1` creó la VM Generación 2 (versión `12.0`), con `32 GB` de RAM estática (`Dynamic=False`), `10` vCPU, virtualización anidada expuesta (`ExposeVirtualizationExtensions=True`), servicio de integración *Time Synchronization* desactivado (`Enabled=False`) y disco dedicado `cinder.vhdx` de `256 GB` fijo, reutilizando las redes `lab-mgmt`, `lab-provider` y `lab-nat` en modo `DeferCloudInit`.
- **Aclaración sobre el nombre de VM en Hyper-V y el SO instalado:** aunque el objeto VM en Hyper-V conservó el nombre `00-os-ubuntu2604-aio` de su creación inicial, antes de arrancar se adjuntó la plantilla oficial **Ubuntu Server 24.04.5 LTS (Noble)** (único Ubuntu soportado por Kolla-Ansible 2026.1; confirmado dentro del invitado en `2026-12-27_m2-1-01_kvm-anidado_lab-aio.md` con disco de SO `sda` de `64 GB`, disco Cinder `sdb` de `256 GB` y hostname inicial `00-os-ubuntuserver2404-aio`, que se normalizará a `lab-aio` en M2-2 Paso 2).
- **Nota sobre la tabla §5:** el texto `System.Object[]` en la fila `NICs / MAC Spoofing` se debió a un error de precedencia del operador `-join` en la primera versión del script (ya corregido en `scripts/hyperv/02-crear-vms-lab.ps1`). Las dos interfaces (`eth0` y `eth1`) y ambos discos fueron confirmados en el sistema invitado; se recomienda ejecutar `03-inventario-vm.ps1` tras apagar la VM para archivar el inventario completo y registrar el punto de control apagado antes de M2-2.

---

*Generado automáticamente por `02-crear-vms-lab.ps1`.*
