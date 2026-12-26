# Evidencia: M2-1 · Verificación previa del host Windows con Hyper-V

| Campo | Valor |
|---|---|
| **Fecha** | 2026-12-23 |
| **Nodo / Entorno** | Host de laboratorio (Intel) · Windows con rol Hyper-V |
| **Módulo / Laboratorio** | [M2-1 · §A.1](../../docs/02-laboratorio/m2-1-host-hyperv.md#a1-comprobaciones-iniciales-de-solo-lectura) |
| **Usuario / Privilegios** | PowerShell como administrador (`01-verificar-host-corregido.ps1`, solo lectura) |
| **Comando(s)** | Ejecución de `scripts/hyperv/01-verificar-host-corregido.ps1` |
| **Versión relevante** | Windows Pro Build `26300` · módulo Hyper-V `2.0.0.0` · versión máxima de VM `12.0` |

## Salida real (informe generado por el script; redactados únicamente el nombre del equipo y el modelo exacto de CPU)

```text
﻿# Informe de verificacion del host Hyper-V

**Proyecto:** CursoOpenStack
**Modulo:** M2-1 - Host Hyper-V
**Fase:** E2a
**Fecha:** 2026-12-23 09:10:45
**Equipo:** [redactado: host de laboratorio (Intel)]
**Impacto:** READ-ONLY

## 1. Sistema operativo
| Propiedad | Valor |
|---|---|
| Windows | Windows 10 Pro |
| Version | 2009 |
| Build | 26300 |

## 2. Modulo Hyper-V
| Propiedad | Valor |
|---|---|
| Modulo | Hyper-V |
| Version | 2.0.0.0 |

## 3. Procesador y virtualizacion
| Propiedad | Valor |
|---|---|
| Procesador | [redactado: procesador x86_64 — host de laboratorio (Intel)] |
| VM Monitor Mode Extensions | False |
| Virtualizacion firmware | False |
| SLAT | False |

## 4. Estado del hipervisor
| Propiedad | Valor |
|---|---|
| HypervisorPresent |
| True |

## 5. Servicios Hyper-V
| Servicio | Estado | Inicio |
|---|---|---|
| vmcompute |
| Running |
| Manual |
| vmms |
| Running |
| Automatic |

## 6. Versiones de configuracion de VM
| Nombre | Version | Predeterminada |
|---|---|---|
| Actualización de aniversario de Microsoft Windows 10/Server 2016 |
| 8.0 |
| False |
| Microsoft Windows 10 Creators Update |
| 8.1 |
| False |
| Microsoft Windows 10 Fall Creators Update/Server 1709 |
| 8.2 |
| False |
| Actualización de abril de 2018 de Microsoft Windows 10/Server 1803 |
| 8.3 |
| False |
| Actualización de octubre de 2018 de Microsoft Windows 10/Server 2019 |
| 9.0 |
| False |
| Actualización de mayo de 2019 de Microsoft Windows 10/Server 1903 |
| 9.1 |
| False |
| Microsoft Windows 10 Actualización/Server 2004 mayo 2020 |
| 9.2 |
| False |
| Microsoft Windows 10 (Manganeso) |
| 9.3 |
| False |
| Microsoft Windows Server 2022 |
| 10.0 |
| False |
| Microsoft Host OS (Cobalt+) |
| 10.5 |
| False |
| Microsoft Windows 11 (22H2) |
| 11.0 |
| False |
| Microsoft Windows 11 (Copper) |
| 11.1 |
| False |
| Microsoft Windows 11 (Zinc) |
| 11.2 |
| False |
| Microsoft Windows Server 2025 |
| 12.0 |
| True |

## 7. Configuracion del host
| Propiedad | Valor |
|---|---|
| Equipo |  |
| Migracion habilitada |  |
| Ruta de VMs |  |

## 8. Maquinas virtuales
No existen maquinas virtuales registradas.

## 9. Conmutadores virtuales
| Nombre | Tipo |
|---|---|
| Default Switch |
| Internal |

## 10. Redes NAT
No se detectaron redes NAT existentes.

## 11. Virtualizacion anidada
No hay VMs para comprobar virtualizacion anidada.

## 12. Advertencias
- No se pudieron confirmar todas las capacidades de virtualizacion.

## 13. Resumen
| Indicador | Resultado |
|---|---|
| VMs registradas | 0 |
| Conmutadores | 1 |
| Redes NAT | 0 |
| Advertencias | 1 |


---
*Generado automaticamente por 01-verificar-host.ps1*
*No se modificaron recursos del host.*
```

## Interpretación y comprobación

- **Hyper-V operativo:** `HypervisorPresent: True`, servicios `vmms` (`Automatic`) y `vmcompute` (`Manual`) en estado `Running`, módulo `Hyper-V 2.0.0.0` disponible.
- **Versiones de configuración de VM soportadas:** desde `8.0` hasta `12.0` (predeterminada), superando tanto el requisito de Intel (`>= 8.0`) como el de AMD (`>= 9.3`).
- **Redes NAT previas:** `0` redes `NetNat` activas antes de crear `lab-nat` (sin conflicto con el límite de una sola `NetNat` por host).
- **Matiz técnico sobre `Win32_Processor`:** cuando el hipervisor Hyper-V ya está en ejecución (`HypervisorPresent: True`), las propiedades WMI `VMMonitorModeExtensions`, `VirtualizationFirmwareEnabled` y `SecondLevelAddressTranslationExtensions` suelen informar `False` desde la partición raíz; no indica fallo de virtualización (confirmado posteriormente en `lab-aio` mediante `2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`).
- **Incidencias detectadas en el script generador:** el informe presenta tablas multilínea desalineadas (por aplanamiento de arrays en `Add-ReportTable`) y la sección 7 vacía (variable `$vmHost` sin asignar). Estos hallazgos quedan registrados en la revisión de scripts de [`scripts/README.md`](../../scripts/README.md).
