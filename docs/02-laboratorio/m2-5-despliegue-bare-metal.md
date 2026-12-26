# M2-5 · Despliegue en nodos físicos con Kolla-Ansible (E3c)

> 🟦 **Estado: plantilla inicial.** Documento de la fase **E3c**: despliegue final sobre los nodos
> físicos (Perfil C) con Kolla-Ansible sobre **OpenStack 2024.1 Caracal** (rama
> `unmaintained/2024.1`). Se completará tras E2c con la configuración real verificada. No contiene
> comandos ejecutados; todo lo indicado aquí es **propuesto**. Consulta versiones exactas y fuentes
> en [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-caracal-20241).

---

## Propósito

Cerrar el ciclo de infraestructura del proyecto reproduciendo sobre nodos físicos el mismo
despliegue validado en las máquinas virtuales (E3a/E3b), aplicando los ajustes registrados en
[De Hyper-V a nodos físicos](de-hyperv-a-bare-metal.md).

## Contenido previsto

| Sección | Contenido |
|---|---|
| A · Preparación | Inventario `multinode` con direcciones IP reales y nombres de interfaz físicos (`eno*`/`ens*`), `globals.yml` (`docker_registry` y `docker_namespace` confirmados en E2a, `openstack_release: "2024.1"`, `neutron_plugin_agent: "openvswitch"`, `kolla_container_engine: "docker"`, `enable_cinder_backend_lvm: "yes"`, `enable_swift: "yes"`) y nuevo `passwords.yml` con permisos `600` |
| B · Despliegue | Ciclo `bootstrap-servers` → `prechecks` → `pull` → `deploy` → `post-deploy` (contrastado en la guía rápida 2024.1) |
| C · Verificación | Servicios activos, agentes de red (ML2/OVS), volúmenes en Cinder, hipervisor con aceleración `kvm` nativa e IP flotantes alcanzables desde el host de laboratorio |
| D · Diagnóstico | Tabla síntoma → causa → comprobación → solución (consulta [M2-2 · Diagnóstico rápido](m2-2-aio-hyperv.md#diagnóstico-rápido-de-incidencias-frecuentes-e2a)) |
| E · Limpieza | `kolla-ansible destroy` con confirmación explícita y plan de reversión |

## Prerrequisitos (procedentes de E2c)

- NIC1 y NIC2 configuradas y conectadas a sus respectivos conmutadores (NIC2 activa y sin IP).
- Grupo de volúmenes LVM `cinder-volumes` creado en el nodo de almacenamiento (con confirmación y
  reversión documentada).
- Motor de contenedores seleccionado (`docker` por defecto; `podman` soportado en 2024.1).
- Dirección VIP interna (`kolla_internal_vip_address`) reservada y decisión sobre `enable_haproxy`
  tomada.
- Medidas de aislamiento de red aplicadas (Caracal está en estado *Unmaintained*).

## Criterios de salida

- Despliegue repetible desde cero al menos dos veces.
- Evidencias reales completas archivadas en `evidencias/m2/`.
- [Matriz de cobertura del examen](../00-cobertura-examen.md) actualizada.

---

**Anterior:** [M2-4 · Preparación de nodos físicos](m2-4-bare-metal-preparacion.md)
