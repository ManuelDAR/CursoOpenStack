# OpenStack Solution Architect — nivel avanzado (roadmap)

> 📋 **Estado: reservado, sin desarrollar.** Este nivel queda previsto en la arquitectura
> documental del repositorio como ampliación futura avanzada, conforme al alcance acordado: la
> prioridad inicial es completar la formación para la certificación COA.

---

## Origen

Contenido tomado del programa **OpenStack Solution Architect** de C-DAC, nivel avanzado, 62 horas
(17 teóricas + 45 de laboratorio) más 9 horas de examen simulado.

## Temario previsto

| Bloque | Contenidos |
|---|---|
| **Todos los contenidos de Integrator** | Base obligatoria |
| **Software Defined Networking** | Visión general, arquitectura, herramientas, protocolos y estándares |
| **SDN Architecture** | Arquitecturas SDN |
| **Protocols and Standards** | OpenFlow, OVSDB, BGP, EVPN |
| **Network Controller Orchestration** | Orquestación de controladores de red |
| **Network Function Virtualization** | NFV |
| **Mininet** | Instalación, configuración y uso |
| **Floodlight** | Instalación, configuración y uso |
| **Open vSwitch** | Instalación, configuración y uso |
| **Cloud orchestration and management** | 4 h teóricas + 16 h de laboratorio |
| **High Availability** | Alta disponibilidad de controladores |
| **Backup and Disaster Recovery** | Respaldo y recuperación ante desastres |
| **DevOps** | Prácticas DevOps aplicadas a la infraestructura |
| **Backup and Replication** | Configuración de respaldo y réplica |

## Servicios y herramientas implicados

| Herramienta | Función |
|---|---|
| **Neutron SDN** | Integración con controladores SDN |
| **Open vSwitch** | Switch virtual programable |
| **Mininet** | Emulación de redes SDN |
| **Floodlight / ONOS / Ryu** | Controladores SDN |
| **Designate** | DNS como servicio |
| **Manila** | Shared File Systems |
| **Ironic** | Provisioning de bare metal |
| **Barbican** | Almacén de claves |

## Relación con los niveles anteriores

Este nivel **no se evalúa en el examen COA** ni en el Integrator. Su valor está en el diseño de
arquitecturas de red avanzadas y en la operación de alta disponibilidad, lo que requiere un
entorno de laboratorio sustancialmente mayor.

## Estado de desarrollo

| Elemento | Estado |
|---|---|
| Documentación teórica | ⏳ Pendiente |
| Laboratorios | ⏳ Pendiente |
| Evaluaciones | ⏳ Pendiente |
| Requisitos de hardware | ⏳ Por definir — requiere hardware adicional considerable |

## Criterios para iniciar este nivel

1. Haber completado y verificado el nivel Integrator.
2. Disponer de hardware adicional o de un entorno cloud externo para SDN y HA.
3. Haber definido un entorno que permita probar fallos y recuperación sin riesgo.