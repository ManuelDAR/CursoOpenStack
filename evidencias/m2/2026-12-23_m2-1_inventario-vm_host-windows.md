# Evidencia: M2-1 · Inventario técnico de la VM del Perfil A en Hyper-V

| Campo | Valor |
|---|---|
| **Fecha** | 2026-12-23 |
| **Nodo / Entorno** | Host de laboratorio (Intel) · VM `00-os-ubuntu2404-aio` (hostname Linux posterior: `lab-aio`) |
| **Módulo / Laboratorio** | [M2-1 · §A.5–§A.7](../../docs/02-laboratorio/m2-1-host-hyperv.md#a5-creación-y-configuración-de-la-vm-generación-2-anidación-y-red) |
| **Usuario / Privilegios** | PowerShell como administrador (`03-inventario-vm.ps1`, solo lectura) |
| **Comando(s)** | Ejecución de `scripts/hyperv/03-inventario-vm.ps1 -VMName 00-os-ubuntu2404-aio` |
| **Versión relevante** | Hyper-V Generación 2 · versión de configuración `12.0` |

## Salida real (informe generado por el script; redactado únicamente el nombre del equipo anfitrión)

```text
﻿# Inventario tecnico de maquina virtual

**Proyecto:** CursoOpenStack
**Modulo:** M2-1 - Host Hyper-V
**Fase:** E2a
**Fecha de captura:** 2026-12-23 10:00:48
**Host:** [redactado: host de laboratorio (Intel)]
**VM:** 00-os-ubuntu2404-aio
**Impacto:** READ-ONLY

## 1. Identificacion general
| Propiedad | Valor |
| --- | --- |
| Nombre | 00-os-ubuntu2404-aio |
| Estado | Off |
| Generacion | 2 |
| Version de configuracion | 12.0 |
| Ruta de configuracion | C:\Hyper-V\VirtualMachines |
| Ruta de checkpoints | C:\Hyper-V\VirtualMachines |
| Sistema operativo del host | Windows 10 Pro |
| Build del host | 26300 |

## 2. Memoria RAM
| Propiedad | Valor |
| --- | --- |
| Memoria de inicio | 32.00 GB |
| Memoria dinamica habilitada | False |
| Memoria minima | 512.00 MB |
| Memoria maxima | 1.00 TB |
| Buffer de memoria | 20% |
| Prioridad de memoria | 50 |

## 3. Procesador virtual
| Propiedad | Valor |
| --- | --- |
| Procesadores virtuales | 10 |
| Virtualizacion anidada | True |
| Compatibilidad de migracion | False |
| Compatibilidad con SO antiguos | False |
| Limite de CPU | 100% |
| Reserva de CPU | 0% |
| Peso relativo | 100 |

## 4. Discos virtuales adjuntos
| Controlador | Numero | Ubicacion | Ruta | Formato | Tipo | Capacidad virtual | Tamano archivo |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SCSI |
| 0 |
| 1 |
| C:\Hyper-V\VirtualHardDisks\00-os-ubuntu2404-aio_2C0FE610-FAFD-4D82-87BC-FDF7FAAE90AB.avhdx |
| VHDX |
| Differencing |
| 64.00 GB |
| 4.00 MB |
| SCSI |
| 0 |
| 2 |
| C:\Hyper-V\VirtualHardDisks\00-cinder_9F1033D4-D018-4BAE-84D4-334EE458ABE6.avhdx |
| VHDX |
| Differencing |
| 256.00 GB |
| 5.00 MB |
| SCSI |
| 0 |
| 3 |
| C:\Hyper-V\VirtualHardDisks\00-swift_10CE3417-B9B3-4AE7-AA60-E764B4C8FEC2.avhdx |
| VHDX |
| Differencing |
| 256.00 GB |
| 5.00 MB |
| SCSI |
| 0 |
| 4 |
| C:\Hyper-V\VirtualHardDisks\01-swift_98FA5DBD-7195-4357-B72F-6AAD350310C8.avhdx |
| VHDX |
| Differencing |
| 256.00 GB |
| 5.00 MB |
| SCSI |
| 0 |
| 5 |
| C:\Hyper-V\VirtualHardDisks\02-swift_F9BE8E26-71BA-4C36-BEA0-4ED61E20F50D.avhdx |
| VHDX |
| Differencing |
| 256.00 GB |
| 5.00 MB |

## 5. Unidades opticas
| Controlador | Numero | Ubicacion | ISO adjunta |
| --- | --- | --- | --- |
| SCSI |
| 0 |
| 0 |
| C:\Hyper-V\Plantillas\UbuntuServer\Cloud-Init\seed.iso |

## 6. Adaptadores de red
| Adaptador | Switch virtual | Estado | Direccion MAC | MAC dinamica | MAC Spoofing | Modo VLAN | VLAN ID | Direcciones IP reportadas |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Adaptador de red |
| lab-mgmt |
|  |
| 000000000000 |
| True |
| On |
| Untagged |
| 0 |
| No disponible |
| Adaptador de red |
| lab-provider |
|  |
| 000000000000 |
| True |
| On |
| Untagged |
| 0 |
| No disponible |

## 7. Firmware y seguridad
| Propiedad | Valor |
| --- | --- |
| Tipo de firmware | UEFI |
| Secure Boot | Off |
| Plantilla Secure Boot | MicrosoftWindows |
| Orden de arranque, System.Object[] |

## 8. Servicios de integracion Hyper-V
| Servicio | Habilitado | Estado principal | Estado secundario |
| --- | --- | --- | --- |
| Interfaz de servicio invitado |
| False |
|  |
|  |
| Latido |
| True |
|  |
|  |
| Intercambio de pares clave-valor |
| True |
|  |
|  |
| Cierre |
| True |
|  |
|  |
| Sincronización de hora |
| False |
|  |
|  |
| VSS |
| True |
|  |
|  |

## 9. Configuracion y puntos de control (Checkpoints)
| Propiedad | Valor |
| --- | --- |
| Tipo de checkpoint | Standard |
| Checkpoint habilitado | True |
| Ruta de checkpoints | C:\Hyper-V\VirtualMachines |

### 9.1 Puntos de control existentes
| Nombre | ID | Fecha de creacion | Tipo | Estado |
| --- | --- | --- | --- | --- |
| Lista para arrancar - (23/12/2026 - 09:51:47 a. m.) |
| ef2fcf79-3d11-4837-9909-3c35f5fa5439 |
| 12/23/2026 09:51:47 |
| Standard |
| Off |

### 9.2 Resumen de puntos de control
| Indicador | Resultado |
| --- | --- |
| Total de checkpoints | 1 |
| Checkpoint mas reciente | Lista para arrancar - (23/12/2026 - 09:51:47 a. m.) |
| Fecha del ultimo checkpoint | 12/23/2026 09:51:47 |

## 10. Configuracion adicional
| Propiedad | Valor |
| --- | --- |
| Accion de inicio automatico | StartIfRunning |
| Retraso de inicio | 0 |
| Accion de apagado automatico | Save |
| Estado de checkpoints | Standard |
| Proteccion de checkpoints | No disponible |
| Ruta de memoria inteligente | C:\Hyper-V\VirtualMachines |

## 11. Resumen de recursos
| Recurso | Cantidad / Estado |
| --- | --- |
| Procesadores virtuales | 10 |
| Memoria inicial | 32.00 GB |
| Discos virtuales | 5 |
| Unidades opticas | 1 |
| Adaptadores de red | 2 |
| Checkpoints | 1 |
| Virtualizacion anidada | True |
| Tipo de checkpoint | Standard |
| Total de checkpoints | 1 |


---
*Informe generado automaticamente por 03-inventario-vm.ps1*
*Este script no modifica la configuracion de la maquina virtual.*
```

## Interpretación y comprobación

- **Configuración de VM verificada:** Generación 2 (UEFI), versión `12.0`, `Secure Boot: Off`, memoria estática (`DynamicMemoryEnabled: False`), virtualización anidada habilitada (`ExposeVirtualizationExtensions: True`).
- **Red en la VM:** dos adaptadores conectados a `lab-mgmt` y `lab-provider`, ambos con `MacAddressSpoofing: On`.
- **Reloj:** servicio de integración `Sincronización de hora` deshabilitado (`False`) para delegar la hora en `chrony` dentro de Ubuntu.
- **Almacenamiento e imagen cloud:** 5 discos virtuales adjuntos (SO + Cinder + 3 discos para Swift) más unidad óptica con `seed.iso` (`cloud-init`), y un *checkpoint* estándar tomado con la VM en estado `Off` (los discos aparecen como `.avhdx` diferenciales por ese *checkpoint*).
- **Pendiente en el host Windows:** captura de los conmutadores virtuales (`Get-VMSwitch`), IPs de `vEthernet (lab-mgmt)` / `vEthernet (lab-provider)` (`Get-NetIPAddress`) y red NAT (`Get-NetNat`) tras crearlos, además de la prueba de restauración de *checkpoint* con la VM apagada.
- **Incidencias detectadas en el script generador:** `03-inventario-vm.ps1` usa una ruta local fija, escribe sin prefijo `local-` y aplana filas de tabla Markdown (`Add-Table` y `Orden de arranque, System.Object[]`); ver auditoría en [`scripts/README.md`](../../scripts/README.md).
