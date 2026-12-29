# Evidencia: M2-1 · Conmutadores virtuales y red NAT del laboratorio

| Campo | Valor |
| --- | --- |
| **Fecha** | 2026-12-27 |
| **Nodo / Entorno** | Host de laboratorio (Intel) · nombre de equipo [valor enmascarado por el script] |
| **Módulo / Laboratorio** | M2-1 · §A.3 Conmutadores virtuales y red NAT |
| **Tipo de captura** | En ejecución (`scripts/hyperv/01-creacion-de-conmutadores.ps1`, REDES EXISTENTES CONSERVADAS / SIN MODIFICACIONES) |
| **Usuario / Privilegios** | [valor enmascarado por el script] · PowerShell administrador |
| **Comando(s)** | `.\scripts\hyperv\01-creacion-de-conmutadores.ps1` |
| **Versión relevante** | Microsoft Windows 11 Pro (build 26300) · OpenStack 2026.1 Gazpacho |

## 1. Resultado de la ejecución

**Se identificaron redes de laboratorio existentes y se conservaron sin cambios.** Se registraron únicamente los detalles de las redes del laboratorio (`lab-mgmt`, `lab-provider` y `lab-nat`) y el script finalizó sin crear nuevas redes.

## 2. Conmutadores virtuales del laboratorio

| Nombre | Tipo | AllowManagementOS |
| --- | --- | --- |
| lab-mgmt | Internal | True |
| lab-provider | Internal | True |

## 3. Direcciones IPv4 en adaptadores vEthernet del laboratorio

| Adaptador | Dirección IPv4 | Prefijo | Estado |
| --- | --- | --- | --- |
| vEthernet (lab-provider) | 172.16.30.1 | 24 | Preferred |
| vEthernet (lab-mgmt) | 172.16.10.1 | 24 | Preferred |

## 4. Red NAT del laboratorio

| Nombre | Prefijo interno | Activa |
| --- | --- | --- |
| lab-nat | 172.16.10.0/24 | True |

## 5. Acciones registradas

- Se identificaron redes existentes del laboratorio (lab-mgmt / lab-provider / lab-nat).
- Decisión del autor: conservar las redes existentes y finalizar sin crear nuevas redes.

## 6. Advertencias

No se detectaron advertencias.

## Interpretación

Los dos conmutadores internos del laboratorio (`lab-mgmt` y `lab-provider`), sus interfaces
`vEthernet` en el host (`172.16.10.1/24` y `172.16.30.1/24` en estado `Preferred`) y la red NAT
única `lab-nat` (`172.16.10.0/24`, `Active: True`) están correctamente configurados y validados. El
script detectó su existencia, registró únicamente las redes del laboratorio y finalizó sin crear
duplicados, cumpliendo M2-1 §A.3.

---

*Generado automáticamente por `01-creacion-de-conmutadores.ps1` (solo se informan las redes del laboratorio).*
