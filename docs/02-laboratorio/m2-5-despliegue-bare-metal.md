# M2-5 · Despliegue en nodos físicos con Kolla-Ansible (E3c)

> 🟦 **Estado: plantilla inicial.** Documento de la fase **E3c**: despliegue final sobre los nodos
> físicos (Perfil C) con Kolla-Ansible sobre **OpenStack 2026.1 Gazpacho** (rama `stable/2026.1`,
> instalación nueva). Se completará tras E2c con la configuración real verificada. No contiene
> comandos ejecutados; todo lo indicado aquí es **propuesto**. Consulta versiones exactas y fuentes
> en [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261).

---

## Propósito

Cerrar el ciclo de infraestructura del proyecto reproduciendo sobre nodos físicos el mismo
despliegue validado en las máquinas virtuales (E3a/E3b), aplicando los ajustes registrados en
[De Hyper-V a nodos físicos](de-hyperv-a-bare-metal.md).

## Contenido previsto

| Sección | Contenido |
|---|---|
| A · Preparación | Inventario `multinode` 2026.1 con direcciones IP reales y nombres de interfaz físicos (`eno*`/`ens*`), `globals.yml` (`quay.io/openstack.kolla`, `kolla_base_distro: "ubuntu"`, `openstack_release: "2026.1"`, `neutron_plugin_agent: "openvswitch"`, `kolla_container_engine: "docker"`, `enable_cinder: true`, `enable_cinder_backend_lvm: true`, `enable_cinder_backup: false`) y nuevo `passwords.yml` con permisos `600` |
| B · Despliegue | Ciclo con la CLI Python 2026.1 (`ANSIBLE_BECOME_ASK_PASS=true`): `bootstrap-servers` → Paso 7.5 (`dbus`/`docker`) → `prechecks --use-test-images` → `pull` → `deploy` → `post-deploy` (`clouds.yaml` y `admin-openrc.sh`) |
| C · Verificación | Servicios activos (incluidos ProxySQL + MariaDB y `kolla_toolbox`), agentes de red (ML2/OVS), volúmenes en Cinder, hipervisor con aceleración `kvm` nativa e IP flotantes alcanzables desde el host de laboratorio |
| D · Diagnóstico | Tabla síntoma → causa → comprobación → solución (consulta [M2-2 · Diagnóstico rápido](m2-2-aio-hyperv.md#diagnóstico-rápido-de-incidencias-frecuentes-e2a)) |
| E · Limpieza | `ANSIBLE_BECOME_ASK_PASS=true kolla-ansible destroy -i <inventario> --yes-i-really-really-mean-it` con confirmación explícita y plan de reversión |

## Prerrequisitos (procedentes de E2c)

- Ubuntu 24.04 LTS (Noble) instalado en todos los nodos; NIC1 y NIC2 configuradas y conectadas a
  sus respectivos conmutadores (NIC2 activa y sin IP).
- Grupo de volúmenes LVM `cinder-volumes` creado en el nodo de almacenamiento (con confirmación y
  reversión documentada).
- Motor de contenedores seleccionado (`docker` por defecto; `podman` soportado en 2026.1).
- Dirección VIP interna (`kolla_internal_vip_address`) reservada y decisión sobre `enable_haproxy`
  tomada.
- Medidas de aislamiento de red e higiene de laboratorio aplicadas (ver
  [Arquitectura del laboratorio §6](arquitectura-del-lab.md#6-seguridad-e-higiene-del-laboratorio-aislado)).

## Criterios de salida

- Despliegue repetible desde cero al menos dos veces.
- Evidencias reales completas archivadas en `evidencias/2026.1/`.
- [Matriz de cobertura del examen](../00-cobertura-examen.md) actualizada.

---

**Anterior:** [M2-4 · Preparación de nodos físicos](m2-4-bare-metal-preparacion.md)
