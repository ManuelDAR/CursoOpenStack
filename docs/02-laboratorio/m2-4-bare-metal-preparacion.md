# M2-4 · Preparación de nodos físicos (Perfil C)

> 🟦 **Estado: en desarrollo.** Este módulo prepara los **nodos físicos** del laboratorio para la
> fase **E2c** (Perfil C: tres nodos mínimos —controlador, cómputo y almacenamiento— más un cuarto
> nodo opcional como segundo cómputo), alineados con **OpenStack 2026.1 Gazpacho** (instalación
> nueva). No contiene procedimientos ejecutados ni verificados. Consulta la tabla única de
> requisitos en
> [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261) y
> las diferencias frente al entorno virtual en
> [De Hyper-V a nodos físicos](de-hyperv-a-bare-metal.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Inventariar de forma genérica el hardware real de cada nodo físico (`lscpu`, `lsblk`, `ip -br link`,
   `free -h`) y comprobar que cumple los requisitos de virtualización y recursos.
2. Instalar **Ubuntu 24.04 LTS (Noble)** (única versión de Ubuntu soportada en Kolla-Ansible
   2026.1; Ubuntu 22.04 Jammy fue retirado en 2025.1) en los nodos según el plan autorizado.
3. Configurar las **dos interfaces de red** por nodo (NIC1 para gestión/API/túnel/almacenamiento y
   NIC2 para la red externa sin IP) y su conexión a los conmutadores correspondientes.
4. Verificar la disponibilidad de KVM nativo en cada nodo de cómputo (**sin** instalar `libvirtd`
   en el host, porque Kolla lo ejecuta dentro del contenedor `nova_libvirt`).
5. Configurar sincronización horaria (NTP con `chrony`), nombres de host y `/etc/hosts` coherentes
   entre nodos.
6. Preparar el entorno virtual de Python (`venv`), `ansible-core>=2.19,!=2.19.0,<2.20.99` y
   `kolla-ansible` de la rama `stable/2026.1` (con `libdbus-glib-1-dev` en el nodo de despliegue).
7. Documentar el direccionamiento IP real de cada plano de red del laboratorio.
8. Planificar y ejecutar (con confirmación explícita y plan de reversión) el particionado del
   almacenamiento para separar el sistema operativo y crear el grupo de volúmenes `cinder-volumes`.

## Conocimientos necesarios

- [M0 · Fundamentos de cloud y virtualización](../01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md)
- [M1 · Visión general de OpenStack](../01-fundamentos/m1-vision-general-de-openstack.md)
- [M2-1 · Host Hyper-V](m2-1-host-hyperv.md) a [M2-3 · Multinodo sobre Hyper-V](m2-3-multinodo-hyperv.md) (si completaste antes la etapa virtual)
- Administración básica de Linux: red, servicios, LVM, usuarios y permisos

## Requisitos previos

- Al menos tres nodos físicos `x86_64` con VT-x o AMD-V/SVM habilitados en BIOS/UEFI y dos
  interfaces de red por nodo (más un cuarto nodo opcional como segundo cómputo).
- Inventario de hardware documentado mediante comandos de solo lectura (`lscpu`, `lsblk`, `ip link`).
- Confirmación explícita y plan de reversión documentado antes de instalar el SO o particionar
  discos.

## Estructura prevista del módulo

| Sección | Contenido |
|---|---|
| A · Fundamentos | Planos de red físicos, direccionamiento, NTP y resolución de nombres |
| B · Administración práctica | Inventario de hardware (`lscpu`, `lsblk`), instalación de Ubuntu 24.04, configuración de NIC1/NIC2 y comprobación de KVM |
| C · Laboratorios | Lab M2-01 · Inventario de hardware · Lab M2-02 · Verificación de KVM · Lab M2-03 · Configuración de red |
| D · Evaluación | Preguntas teóricas, ejercicios y escenario de resolución de incidencias |

## Referencia de diseño

Consulta [Arquitectura del laboratorio](arquitectura-del-lab.md) para la topología, los planos de
red, el almacenamiento (Cinder LVM; Swift retirado de Kolla-Ansible en 2025.1) y las medidas de
higiene de seguridad del laboratorio aislado.

---

## Pendientes que debes resolver antes de ejecutar

| # | Pendiente | Qué bloquea |
|---|---|---|
| 1 | Inventario real de hardware de tus nodos (`lscpu`, `lsblk`, `ip -br link`, número de sockets y discos disponibles) | Planificación de particionado y topología real |
| 2 | Asignación real de direcciones IP por plano de red | Configuración de interfaces |
| 3 | Confirmación explícita y plan de reversión antes de instalar el SO o tocar discos | Instalación del SO y creación de LVM |
| 4 | Verificación de acceso a `quay.io/openstack.kolla` y descarga efectiva de imágenes `2026.1-ubuntu-noble` | Configuración de `globals.yml` y `kolla-ansible pull` |
| 5 | Selección de `kolla_internal_vip_address` (IP libre en gestión) y validación de `enable_haproxy: true` y `enable_keepalived: true` (valores por defecto de 2026.1) | `kolla-ansible prechecks --use-test-images` |
| 6 | Creación previa del grupo de volúmenes LVM `cinder-volumes` en el nodo de almacenamiento (y `enable_cinder_backup: false` en `globals.yml` sin Ceph) | Despliegue con Cinder |
| 7 | Conectividad del host de laboratorio hacia la red externa (2.ª NIC hacia el conmutador 2 o ruta equivalente) | Prácticas de SSH mediante IP flotante (M5 y M8) |

> ⚠️ Ningún pendiente se resuelve con suposiciones: cada uno exige comprobación real o
> documentación oficial (consulta
> [Pendientes y suposiciones](../00-requisitos-y-versiones.md#9-pendientes-y-suposiciones)).

---

**Anterior:** [M2-3 · Multinodo sobre Hyper-V](m2-3-multinodo-hyperv.md) ·
**Siguiente:** [M2-5 · Despliegue en nodos físicos](m2-5-despliegue-bare-metal.md)
