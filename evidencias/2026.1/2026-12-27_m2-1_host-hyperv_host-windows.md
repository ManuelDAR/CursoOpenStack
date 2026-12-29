# Evidencia: M2-1 · Verificación del host Hyper-V

| Campo | Valor |
| --- | --- |
| **Fecha** | 2026-12-27 |
| **Nodo / Entorno** | Host de laboratorio (Intel) · nombre de equipo [valor enmascarado por el script] |
| **Módulo / Laboratorio** | M2-1 · §A.1 Comprobaciones iniciales del host Hyper-V |
| **Tipo de captura** | En ejecución (`scripts/hyperv/01-verificar-host.ps1`, SOLO LECTURA / INTERACTIVO) |
| **Usuario / Privilegios** | [valor enmascarado por el script] · PowerShell administrador |
| **Comando(s)** | `.\scripts\hyperv\01-verificar-host.ps1` |
| **Versión relevante** | Microsoft Windows 11 Pro (build 26300) · OpenStack 2026.1 Gazpacho |

## 1. Sistema operativo

| Propiedad | Valor |
| --- | --- |
| Windows | Microsoft Windows 11 Pro |
| Versión | 10.0.26300 |
| Build | 26300 |
| Arquitectura | 64 bits |

## 2. Módulo Hyper-V

| Propiedad | Valor |
| --- | --- |
| Módulo | Hyper-V |
| Disponible | True |
| Versión | 2.0.0.0 |

## 3. Procesador, memoria y virtualización

| Propiedad | Valor |
| --- | --- |
| Plataforma | Host de laboratorio (Intel) · modelo exacto [valor enmascarado por el script] |
| VM Monitor Mode Extensions | False |
| Virtualización en firmware | False |
| SLAT | False |
| Núcleos / Hilos lógicos | 6 / 12 |
| Memoria física total | 63.7 GB |

## 4. Estado del hipervisor

| Propiedad | Valor |
| --- | --- |
| HypervisorPresent | True |

## 5. Servicios Hyper-V

| Servicio | Estado | Inicio |
| --- | --- | --- |
| vmcompute | Running | Manual |
| vmms | Running | Automatic |

## 6. Versiones de configuración de VM soportadas

| Nombre | Versión | Predeterminada |
| --- | --- | --- |
| Actualización de aniversario de Microsoft Windows 10/Server 2016 | 8.0 | False |
| Microsoft Windows 10 Creators Update | 8.1 | False |
| Microsoft Windows 10 Fall Creators Update/Server 1709 | 8.2 | False |
| Actualización de abril de 2018 de Microsoft Windows 10/Server 1803 | 8.3 | False |
| Actualización de octubre de 2018 de Microsoft Windows 10/Server 2019 | 9.0 | False |
| Actualización de mayo de 2019 de Microsoft Windows 10/Server 1903 | 9.1 | False |
| Microsoft Windows 10 Actualización/Server 2004 mayo 2020 | 9.2 | False |
| Microsoft Windows 10 (Manganeso) | 9.3 | False |
| Microsoft Windows Server 2022 | 10.0 | False |
| Microsoft Host OS (Cobalt+) | 10.5 | False |
| Microsoft Windows 11 (22H2) | 11.0 | False |
| Microsoft Windows 11 (Copper) | 11.1 | False |
| Microsoft Windows 11 (Zinc) | 11.2 | False |
| Microsoft Windows Server 2025 | 12.0 | True |

## 7. Configuración del host Hyper-V

| Propiedad | Valor |
| --- | --- |
| Equipo | [valor enmascarado por el script] |
| Migración habilitada | False |
| Ruta de VMs | C:\Hyper-V\VirtualMachines\ |
| Ruta de discos virtuales | C:\Hyper-V\VirtualHardDisks\ |

## 8. Máquinas virtuales existentes

| Nombre | Generación | Versión | Estado |
| --- | --- | --- | --- |
| Sin registros | Sin registros | Sin registros | Sin registros |

## 9. Conmutadores virtuales

| Nombre | Tipo |
| --- | --- |
| lab-mgmt | Internal |
| lab-provider | Internal |
| Default Switch | Internal |

## 10. Redes NAT existentes

| Nombre | Prefijo IP |
| --- | --- |
| lab-nat | 172.16.10.0/24 |

## 11. Virtualización anidada en VMs existentes

| VM | ExposeVirtualizationExtensions |
| --- | --- |
| Sin registros | Sin registros |

## 12. Advertencias pendientes

No quedan advertencias pendientes.

### 12.1 Advertencias aprobadas por el autor

| Advertencia revisada | Decisión / Nota |
| --- | --- |
| Indicadores WMI de virtualizacion en CPU/firmware parcialmente en False mientras HypervisorPresent=True (habitual con Hyper-V activo; revisar y aprobar si corresponde). | Aprobada por el autor en revisión interactiva |
| Red NetNat existente: lab-nat (172.16.10.0/24) (si ya corresponde a este laboratorio, puedes aprobar esta advertencia). | Ya corresponde a este laboratorio |

## 13. Resumen

| Indicador | Resultado |
| --- | --- |
| Versión máxima de VM | 12.0 |
| VMs registradas | 0 |
| Conmutadores virtuales | 3 |
| Redes NAT | 1 |
| Advertencias aprobadas | 2 |
| Advertencias pendientes | 0 |

## Interpretación

El host Windows 11 Pro (build 26300, host de laboratorio Intel, 63,7 GB RAM, 12 hilos lógicos)
cumple todos los requisitos de M2-1 §A.1: el módulo Hyper-V `2.0.0.0` está operativo,
`HypervisorPresent` es `True`, los servicios `vmms` y `vmcompute` están en ejecución y la versión
máxima de configuración de VM soportada es `12.0` (muy por encima del mínimo `8.0`/`9.3`). Las dos
advertencias iniciales (indicadores WMI en `False` con Hyper-V activo y la presencia de la red
`lab-nat` ya perteneciente a este laboratorio) fueron revisadas y aprobadas interactivamente,
dejando `0` advertencias pendientes.

---

*Generado automáticamente por `01-verificar-host.ps1` (SOLO LECTURA; no se modificaron recursos del host).*
