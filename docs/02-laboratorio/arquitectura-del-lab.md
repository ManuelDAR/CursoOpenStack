# Arquitectura del laboratorio

> 🟦 **Estado: propuesto.** Este documento describe el diseño genérico del laboratorio sobre
> **OpenStack 2026.1 Gazpacho (SLURP)** mediante **instalación nueva** (sin despliegue todavía).
> Las direcciones IP mostradas son **ejemplos de diseño**, no una asignación definitiva. Para
> versiones, fuentes oficiales y requisitos mínimos de cada perfil, consulta la tabla central
> [Versión ↔ requisitos](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261).
> El intento anterior con Caracal 2024.1 quedó archivado en
> [CARACAL-2024.1-ESTADO.md](../historico/CARACAL-2024.1-ESTADO.md).

---

## 1. Decisiones de diseño

| Decisión | Elección | Justificación |
|---|---|---|
| Perfiles de ejecución | **Tres perfiles progresivos:** A (todo en uno en 1 VM), B (multinodo en 3 VMs) y C (nodos físicos) | Permite aprender el despliegue sobre un host de laboratorio con Hyper-V antes de pasar a nodos físicos, sin depender de un modelo de hardware concreto |
| Topología objetivo | **Multinodo** (controlador, cómputo, almacenamiento + segundo cómputo opcional) | Reproduce la arquitectura distribuida real y permite practicar fallos por servicio |
| Hipervisor de cómputo | **KVM / QEMU y libvirt** | Hipervisor nativo de referencia para Nova; en Kolla-Ansible 2026.1 corre en el contenedor `nova_libvirt` junto con `virtlogd` |
| Versión de OpenStack | **2026.1 Gazpacho** (SLURP, *Maintained* hasta 2027-10-27; **instalación nueva**) | Dispone de imágenes oficiales activas para Ubuntu 24.04 LTS y cubre el 95 % práctico del COA vía Kolla-Ansible (ver [Requisitos y versiones](../00-requisitos-y-versiones.md#4-relación-entre-la-versión-del-laboratorio-20261-y-el-examen-coa)) |
| Herramienta, rama y registro | **Kolla-Ansible**, rama `stable/2026.1` (paquete serie `22.x`), registro por defecto **`quay.io/openstack.kolla`** (`2026.1-ubuntu-noble`) | Fija la versión objetivo en contenedores sobre el registro oficial verificado (29 imágenes núcleo comprobadas el 2026-12-26; `prechecks` requiere `--use-test-images`) |
| Sistema operativo de los nodos | **Ubuntu 24.04 LTS (Noble)** | Correspondencia 1:1 con las imágenes `2026.1-ubuntu-noble` en la [matriz de soporte 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html) (Ubuntu 22.04 Jammy fue retirado en 2025.1) |
| Base de datos y balanceo | **MariaDB + ProxySQL** (automático en 2026.1) y **HAProxy + Keepalived** | Arquitectura estándar de Kolla-Ansible 2026.1 (`enable_proxysql: "{{ enable_mariadb }}"`) |
| Mecanismo de red | **ML2 con Open vSwitch** (`neutron_plugin_agent: "openvswitch"`) | Valor por defecto en 2026.1, explícito en `globals.yml` (`ovn` como alternativa; `linuxbridge` retirado en 2026.1); hace visibles los agentes clásicos L3 y DHCP en `openstack network agent list` |
| Almacenamiento | **Cinder** (backend LVM `cinder-volumes`, `enable_cinder_backup: false` inicial) | Swift fue retirado de Kolla-Ansible en 2025.1 y se cubre en [M10](../coa/m10-object-storage-swift.md) con teoría 2026.1 y rutas auxiliares opcionales |
| Esquema de red | **NIC1 = gestión/API/túnel/almacenamiento (con Internet) · NIC2 = externa/`br-ex` sin IP (aislada)** | Esquema estándar de Kolla-Ansible con 2 NIC por nodo; red externa **plana (`flat`)** sin depender de conmutadores administrables |

> **Matiz obligatorio sobre virtualización anidada (etapa Hyper-V).** Según la documentación oficial
> de Microsoft, la virtualización anidada requiere Windows 11 o Windows Server 2022 o superior (y
> versión de configuración de VM 9.3+) con procesadores AMD, o Windows 10 / Windows Server 2016 o
> superior (versión 8.0+) con procesadores Intel. Además, Microsoft cubre únicamente Hyper-V como
> hipervisor invitado y declara que **otros hipervisores (como KVM) dentro de una VM de Hyper-V no
> están soportados oficialmente**. Aunque en la práctica funciona en muchos equipos, siempre debes
> demostrar que `/dev/kvm` existe dentro de la VM, superar el arranque de QEMU con `-accel kvm` y
> comprobar que Nova emplea `virt_type=kvm` (laboratorio M2-1-01 en
> [M2-1 · Host Hyper-V](m2-1-host-hyperv.md)).

---

## 2. Requisitos genéricos y perfiles

Los requisitos mínimos de hardware, la verificación de extensiones VT-x/AMD-V (`lscpu`,
`grep -Ec '(vmx|svm)' /proc/cpuinfo`, `kvm-ok`) y la tabla completa de los tres perfiles (**A**,
**B** y **C**) viven en
[Requisitos y versiones](../00-requisitos-y-versiones.md#1-requisitos-genéricos-de-hardware-y-perfiles-de-laboratorio).

### Regla general de dimensionamiento

- En entornos de laboratorio con recursos ajustados, la **RAM** determina cuántos servicios y
  máquinas virtuales caben simultáneamente (**densidad**), mientras que la **CPU** determina la
  velocidad (**rendimiento**). El sobrecompromiso moderado de vCPU es aceptable porque el examen COA
  evalúa administración, no rendimiento bruto.
- Deja siempre RAM, hilos de CPU y espacio en disco libres en cada nodo (y en el host de
  laboratorio si usas VMs) para el sistema operativo, la caché de página y la estabilidad general.
- **Cuarto nodo opcional (segundo cómputo, no «alta disponibilidad»):** un nodo adicional aislado
  **no** ofrece alta disponibilidad del plano de control, ya que MariaDB/Galera y RabbitMQ exigen un
  quórum de tres controladores. Úsalo como **segundo nodo de cómputo** para practicar agregados de
  hosts (*host aggregates*), zonas de disponibilidad (*availability zones*), migración y evacuación.

---

## 3. Topología multinodo de referencia (Perfiles B y C)

```text
                ┌──────────────────────────────────────┐
                │   HOST DE LABORATORIO                │
                │   SSH · CLI openstack · Horizon      │
                │   (Hyper-V en los perfiles A y B)    │
                └────────┬────────────────────┬────────┘
                         │ NIC de gestión     │ 2.ª NIC o vNIC hacia la red
                         │                    │ externa/proveedor (floating IPs)
                ┌────────▼───────────┐  ┌─────▼─────────────────┐
                │ CONMUTADOR 1       │  │ CONMUTADOR 2          │
                │ con Internet       │  │ AISLADO, sin Internet │
                │ NIC1: gestión/API/ │  │ NIC2: proveedor/      │
                │ túnel/almacenam.   │  │ externa (plana/flat)  │
                └──┬──────┬──────┬───┘  └──────────┬────────────┘
                   │      │      │                 │
        ┌──────────▼──┐ ┌─▼──────┴───┐ ┌───────────▼──┐ ┌─────────────┐
        │ NODO 1      │ │ NODO 2     │ │ NODO 3       │ │ NODO 4      │
        │ CONTROLADOR │ │ CÓMPUTO 1  │ │ ALMACENAM.   │ │ CÓMPUTO 2   │
        │             │ │            │ │              │ │ (opcional)  │
        │ Keystone    │ │ nova-      │ │ cinder-      │ │ nova-       │
        │ Nova API    │ │  compute   │ │  volume      │ │  compute    │
        │ Nova cond.  │ │ (cont.     │ │ (LVM)        │ │ OVS L2      │
        │ Nova sched. │ │  nova_     │ │ VG cinder-   │ │             │
        │ Neutron srv │ │  libvirt)  │ │  volumes     │ │ agregados,  │
        │ Agentes red │ │ OVS L2     │ │ tgtd/iscsid  │ │ AZ, migrac. │
        │ (L3/DHCP/   │ │ iscsid     │ │              │ │ y evacuac.  │
        │  metadata)  │ │            │ │ (Swift fuera │ │             │
        │ Glance      │ │            │ │  de Kolla    │ │             │
        │ Cinder API  │ │            │ │  en 2026.1)  │ │             │
        │ Horizon     │ │            │ │              │ │             │
        │ MariaDB     │ │            │ │              │ │             │
        │ ProxySQL    │ │            │ │              │ │             │
        │ HAProxy     │ │            │ │              │ │             │
        │ RabbitMQ    │ │            │ │              │ │             │
        │ Memcached   │ │            │ │              │ │             │
        │ Placement   │ │            │ │              │ │             │
        └─────────────┘ └────────────┘ └──────────────┘ └─────────────┘
```

### Reparto de servicios por rol

| Nodo | Rol | Servicios principales (Kolla-Ansible 2026.1) |
|---|---|---|
| **Nodo 1** | Controlador y red (`control`, `network`) | Keystone, Nova (`api`, `conductor`, `scheduler`, `novncproxy`), `neutron-server`, agentes de red (`openvswitch`, `L3`, `DHCP`, `metadata`), Glance, Cinder (`api`, `scheduler`), Horizon, MariaDB, **ProxySQL**, HAProxy + Keepalived, RabbitMQ, Memcached, Placement |
| **Nodo 2** | Cómputo (`compute`) | `nova-compute` (con libvirt/KVM + `virtlogd` en `nova_libvirt`), `neutron-openvswitch-agent` (capa 2), `iscsid` |
| **Nodo 3** | Almacenamiento (`storage`) | `cinder-volume` (grupo de inventario `[cinder-volume-lvm]` → `storage`, backend LVM sobre `cinder-volumes`), `tgtd`, `iscsid` |
| **Nodo 4** (opcional) | Segundo cómputo (`compute`) | `nova-compute`, `neutron-openvswitch-agent`, `iscsid`; pruebas de agregados, zonas de disponibilidad, migración y evacuación |

> **Reparto de agentes de red (ML2/OVS sin DVR).** Con Open vSwitch clásico y DVR desactivado, los
> agentes L3, DHCP y metadatos se ejecutan en los hosts del grupo `network` (el controlador en este
> diseño), mientras que los nodos de cómputo ejecutan el agente OVS de capa 2. Con DVR activo o con
> OVN el reparto cambia. En Kolla-Ansible 2026.1 los contenedores envoltorio de agentes Neutron
> (`neutron_agents_wrappers: true`) están activados por defecto y todas las API corren bajo uWSGI.

---

## 4. Red

### Esquema de interfaces (2 NIC por nodo)

Según la [guía rápida de Kolla-Ansible 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html):

- `network_interface`: interfaz principal para el tráfico de gestión y API.
- `neutron_external_interface`: interfaz dedicada a la red externa de Neutron, **activa y sin
  dirección IP** (Kolla la conecta al puente `br-ex`). Si tuviera una IP asignada, las instancias
  no podrían salir hacia la red externa.
- `kolla_internal_vip_address`: dirección IP **libre** en la subred de gestión para el punto de
  entrada interno. Se mantienen `enable_haproxy: true` y `enable_keepalived: true` porque son los
  **valores por defecto** de la
  [guía rápida *all-in-one*](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html)
  y de la [guía de HAProxy](https://docs.openstack.org/kolla-ansible/2026.1/reference/high-availability/haproxy-guide.html)
  de Kolla-Ansible 2026.1 (consultadas el 2026-12-26; la alternativa de desactivar ambos con
  `false` usando la IP de NIC1 queda documentada en [M2-2](m2-2-aio-hyperv.md) Paso 6).
- La interfaz de túnel (`tunnel_interface`) **no puede coincidir** con la interfaz externa.

| Interfaz | Tráfico que transporta | Conexión |
|---|---|---|
| **NIC1** | Gestión, API, túneles VXLAN y almacenamiento | Conmutador 1 (con acceso a Internet) |
| **NIC2** | Red externa/proveedor (`br-ex`, **sin IP**) | Conmutador 2 (aislado, sin Internet) |

### Planos y direccionamiento (ejemplos de diseño)

| Plano | Subred de ejemplo | Interfaz | Propósito |
|---|---|---|---|
| **API y administración** | `172.16.10.0/24` | NIC1 | Endpoints de servicios, SSH, CLI, Horizon |
| **Túnel** | Misma subred de gestión | NIC1 | Tráfico encapsulado VXLAN entre nodos |
| **Almacenamiento** | Misma subred de gestión | NIC1 | Tráfico iSCSI de Cinder en laboratorio pequeño |
| **Externa / proveedor** | `172.16.30.0/24` | NIC2 | Red externa plana (`flat`) sobre `physnet1`; origen de las IP flotantes |
| **Redes de proyecto** | `10.0.X.0/24` | Virtual (Neutron) | Redes autoservicio (*self-service*) y enrutadores virtuales |

> Estas subredes son **ejemplos de diseño**. Adapta y documenta el direccionamiento real de tu
> entorno en E2 antes de desplegar.

### Red externa plana (`flat`) y alcance de IP flotantes

Sin un conmutador físico administrable con soporte VLAN, el tipo de red externa viable es **`flat`**
sobre `physnet1` (NIC2/`br-ex`).

Para poder conectarte por SSH a las instancias mediante sus **IP flotantes** (prácticas de M5 y M8),
el **host de laboratorio necesita visibilidad de capa 2/3 hacia la red externa**:

- En los **perfiles A y B (Hyper-V):** se resuelve añadiendo una vNIC del host de laboratorio en el
  conmutador interno `lab-provider` (sin NAT), con una IP en `172.16.30.0/24` (ver
  [M2-1](m2-1-host-hyperv.md) §A.3).
- En el **perfil C (nodos físicos):** el host de laboratorio necesita una **segunda interfaz de red**
  conectada al conmutador 2 (o un enrutamiento controlado hacia la red externa). Como alternativa
  documentada (descartada por defecto para preservar el aislamiento físico), la red externa podría
  compartir el conmutador 1.

### Principios de aislamiento

1. **La red externa (conmutador 2) no tiene salida directa a Internet.**
2. **La única salida a Internet del laboratorio es la red de gestión (conmutador 1)**, usada para
   descargar paquetes e imágenes.
3. **Acceso restringido desde la red local:** SSH solo por clave pública, Horizon y las API
   restringidos por cortafuegos al host de laboratorio y **nunca expuestos a Internet**.
4. **No dependes de VLAN físicas ni de conmutadores administrables:** el enrutamiento, NAT y
   segmentación se practican dentro de Neutron.

### Qué se practica en cada plano

| Concepto del examen COA | Dónde se practica |
|---|---|
| Redes de proyecto, subredes y enrutadores | Neutron, sobre redes autoservicio (*self-service*) |
| IP flotantes | Red externa (`NIC2`/`br-ex`) hacia instancias privadas |
| Grupos de seguridad y reglas | Neutron, aplicados en los puertos de cada instancia |
| DHCP | Agente DHCP de Neutron en el grupo `network` |
| Conectividad entre subredes | Enrutador virtual de Neutron |
| Interfaces de instancia | Puertos de Neutron adjuntos a instancias |

---

## 5. Almacenamiento

### Distribución propuesta por rol

| Nodo | Contenido |
|---|---|
| **Controlador** | Sistema operativo, MariaDB + ProxySQL, RabbitMQ, Memcached, imágenes de Glance y registros |
| **Cómputo** | Sistema operativo, discos de instancias (`qcow2`) e instantáneas |
| **Almacenamiento** | Sistema operativo y grupo de volúmenes LVM `cinder-volumes` (Cinder LVM + iSCSI `tgtd`/`iscsid`) |

### Prerrequisito de Cinder con backend LVM

Kolla-Ansible 2026.1 con `enable_cinder: true` y `enable_cinder_backend_lvm: true` requiere que
exista previamente un **grupo de volúmenes LVM llamado `cinder-volumes`** en el nodo del grupo
`[cinder-volume-lvm]` (el nodo `storage01` en multinodo o `localhost` en el perfil A):

- **Importante sobre `enable_cinder_backup` en 2026.1:** en Kolla-Ansible 2026.1
  `enable_cinder_backup` viene activado (`true`) por defecto con `cinder_backup_driver: "ceph"`. En
  un laboratorio con **LVM sin Ceph**, debes fijar **`enable_cinder_backup: false`** en
  `globals.yml` hasta que configures un *backend* NFS o S3 compatible para las prácticas de copias
  de seguridad en M9.
- En **máquinas virtuales (perfiles A y B):** añade un segundo disco virtual dedicado y crea sobre
  él el volumen físico (`pvcreate`) y el grupo de volúmenes `cinder-volumes` (`vgcreate`).
- En **nodos físicos (perfil C):** si dispones de un solo disco físico por nodo, planifica el
  particionado durante la instalación del sistema operativo (una partición o volumen lógico para el
  SO y el espacio restante reservado como PV para el VG `cinder-volumes`). Si dispones de un
  segundo disco físico, dedícalo directamente a `cinder-volumes`.
- **Margen libre:** no llenes al máximo los discos ni ejecutes pruebas prolongadas de escritura
  intensiva sobre almacenamiento compartido.

### Situación de Swift en Kolla-Ansible 2026.1

Kolla-Ansible **eliminó el soporte de despliegue de Swift en la serie 2025.1** (ver
[notas de versión 2025.1](https://docs.openstack.org/releasenotes/kolla-ansible/2025.1.html)) y no
publica imágenes `2026.1` de `swift-*` en `quay.io/openstack.kolla`. En consecuencia:

- Los perfiles A, B y C desplegados con Kolla-Ansible 2026.1 **no incluyen discos dedicados XFS ni
  anillos de Swift**.
- El dominio **Object Storage (5 % del COA)** se mantiene en
  [M10 · Object Storage (Swift)](../coa/m10-object-storage-swift.md) con teoría contrastada contra
  [Swift 2026.1](https://docs.openstack.org/swift/2026.1/) y dos rutas prácticas opcionales fuera
  de Kolla-Ansible (VM auxiliar con SAIO / DevStack `2026.1` o Ceph RGW externo).

### Reglas de autorización para operaciones de disco y sistema

> ⚠️ **Ninguna operación de particionado, formateo, limpieza o borrado de datos se ejecuta sin
> autorización explícita, nodo por nodo, y con un plan de reversión documentado.**

| Operación | Requiere confirmación explícita |
|---|---|
| Instalación del sistema operativo en un nodo | ✅ Sí — nodo por nodo |
| Particionado o formateo de discos | ✅ Sí — con plan de reversión |
| Modificación de ajustes en BIOS/UEFI | ✅ Sí |
| Cambios de red en conmutadores o enrutador | ✅ Sí |
| Consultas de solo lectura (`lscpu`, `lsblk`, `ip addr`) | ❌ No |

---

## 6. Seguridad e higiene del laboratorio aislado

Aunque **OpenStack 2026.1 Gazpacho** está en estado *Maintained* hasta el 2027-10-27, las imágenes
preconstruidas de `quay.io/openstack.kolla` están pensadas para evaluación y pruebas (no para
producción). Aplica estas medidas sin excepción:

| Medida | Decisión | Detalle |
|---|---|---|
| Aislamiento de red | **Obligatorio** | Laboratorio privado sin publicación a Internet ni reenvío de puertos |
| Permisos de `passwords.yml` | **`600`** | `/etc/kolla/passwords.yml` legible solo por su propietario y excluido del repositorio en `.gitignore` |
| Autenticación SSH | **Solo por clave** | Contraseñas deshabilitadas; nunca versiones claves privadas, `admin-openrc.sh` ni `clouds.yaml` reales |
| Acceso a Horizon y API | **Restringido** | Permitido únicamente desde el host de laboratorio mediante cortafuegos |
| TLS interno/externo de Kolla | **Desactivado por defecto en el lab** | Simplifica el aprendizaje en red aislada; el riesgo se documenta explícitamente y activar TLS queda como mejora opcional |
| Contraseñas únicas | **Obligatorio** | No reutilices ninguna contraseña del laboratorio en cuentas reales |
| Datos de prueba | **Obligatorio** | Usa exclusivamente imágenes y datos sintéticos de estudio, nunca datos reales o sensibles |

---

## 7. Incertidumbres y puntos por confirmar en ejecución

Consulta la tabla consolidada en
[Pendientes y suposiciones](../00-requisitos-y-versiones.md#9-pendientes-y-suposiciones). En
especial, antes y durante el despliegue 2026.1 debes verificar en tu entorno real:

1. Que KVM anidado expone `/dev/kvm` (`kvm_intel` en host Intel o `kvm_amd` en host AMD) y arranca
   dominios QEMU con aceleración `-accel kvm` verificada (`info kvm` → `kvm support: enabled`).
2. La descarga real de imágenes `2026.1-ubuntu-noble` desde `quay.io/openstack.kolla` con
   `kolla-ansible pull` y la validación de `prechecks --use-test-images` y
   `ANSIBLE_BECOME_ASK_PASS=true`.
3. El comportamiento en ejecución de `enable_haproxy: true` y `enable_keepalived: true` con
   `kolla_internal_vip_address` en un solo controlador, y del nuevo balanceo de MariaDB con
   **ProxySQL**.
4. La visibilidad real desde el host de laboratorio hacia la red externa (`lab-provider` o
   conmutador 2).

---

## 8. Referencias

- [Requisitos y versiones](../00-requisitos-y-versiones.md) — tabla «Versión ↔ requisitos» (2026.1) y perfiles genéricos
- [Kolla-Ansible 2026.1 — support matrix](https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html)
- [Kolla-Ansible 2026.1 — quickstart](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html)
- [Kolla-Ansible 2026.1 — notas de versión](https://docs.openstack.org/releasenotes/kolla-ansible/2026.1.html)
- [Microsoft — Enable nested virtualization](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/enable-nested-virtualization)
