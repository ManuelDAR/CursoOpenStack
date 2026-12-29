# M7 · Networking I — Neutron (redes, subredes y routers)

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E5.
> **Peso en el examen: 30 % compartido con M8.** Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Explicar la arquitectura de Neutron y el papel de sus agentes.
2. Distinguir entre **red provider** y **red selfservice** (tenant) y saber cuándo usar cada una.
3. Crear y gestionar redes, subredes y routers mediante CLI y Horizon.
4. Crear redes externas/publicas y conectarlas a routers de proyecto.
5. Comprender el funcionamiento de DHCP, SNAT y DNAT en Neutron.
6. Gestionar **cuotas** de red por proyecto.
7. Interpretar el estado de los agentes de red y su ubicación.

## Conocimientos necesarios

- [M3 · APIs, Horizon y CLI](m3-apis-horizon-cli.md)
- [M4 · Identity (Keystone)](m4-identity-keystone.md)
- [M1 · Visión general](../01-fundamentos/m1-vision-general-de-openstack.md) § A.3 (planos de red)
- Conceptos de red: routing, NAT, DHCP, VLAN, tunneling

## Contenidos del temario de referencia (C-DAC)

> «Manage network resources, create external/public networks, create project networks, create project
> routers, attach routers to public and project networks, manage network services for a virtual
> environment, manage network quotas, manage network interfaces on compute instances…»

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Arquitectura de Neutron (server, plugins, agents, ML2); tipos de red (flat, VLAN, VXLAN, GRE); provider vs selfservice; routers de proyecto y su namespace; DHCP agent; L3 agent; modelo de puertos |
| **B · Administración práctica** | Creación de redes y subredes; routers; conexión a red externa; DHCP; cuotas de red; inspección de agentes |
| **C · Laboratorios** | Lab M7-01 · Red provider · Lab M7-02 · Red selfservice con router · Lab M7-03 · Conectividad entre dos redes de proyecto · Lab M7-04 · **Escenario abierto** |
| **D · Evaluación** | Preguntas teóricas, ejercicios, escenario de troubleshooting de conectividad |

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa |
|---|---|
| **Red provider** | Se mapea sobre una red física existente; requiere credenciales de red |
| **Red selfservice** | Aislada por VXLAN/GRE; no necesita credenciales de red física |
| **Router de proyecto** | Conecta redes selfservice entre sí y con la red externa |
| **Namespace de router** | Aislamiento del enrutamiento por proyecto; clave para el diagnóstico |
| **Cuotas de red** | Limitan recursos por proyecto; su agotamiento bloquea la creación |
| **Agente L3 / DHCP** | Procesos que materializan la configuración; su caída rompe la conectividad |

## Relación con la arquitectura del laboratorio

La topología del laboratorio
([Arquitectura del laboratorio](../02-laboratorio/arquitectura-del-lab.md) § 4) reproduce esta
separación: NIC1 porta el plano de management/API/tunnel/storage (switch con Internet); NIC2
porta la red provider/external de Neutron (**flat**, switch aislado). Los laboratorios de este
módulo se ejecutan sobre esa base.

> **Mecanismo decidido: ML2/OVS (`openvswitch`).** El laboratorio fija explícitamente
> `neutron_plugin_agent: "openvswitch"` en `globals.yml` (valor por defecto en Kolla-Ansible 2026.1;
> la alternativa moderna es `ovn`, y el antiguo mecanismo `linuxbridge` fue retirado en 2026.1; ver
> [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261)).
> Con OVS clásico (DVR desactivado) los agentes L3, DHCP y metadatos corren en el grupo `network`
> (el controlador) y aparecen en `openstack network agent list`.
>
> **Ampliaciones recomendadas (evidencia complementaria):** añade en el desarrollo de M7/M8 el
> **proxy de metadatos** y las **políticas de calidad de servicio (QoS) de ancho de banda**; ver
> [Mirantis frente al examen COA](../referencias/mirantis-vs-coa.md).
