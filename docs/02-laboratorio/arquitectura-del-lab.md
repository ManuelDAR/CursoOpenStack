# Arquitectura del laboratorio

> 🟦 **Estado: propuesto.** Este documento describe el diseño genérico acordado en la fase E0. No
> se ha instalado, configurado ni verificado todavía ningún entorno. Las direcciones IP mostradas
> son **ejemplos de diseño**, no una asignación definitiva. Para versiones, fuentes oficiales y
> requisitos mínimos de cada perfil, consulta la tabla central
> [Versión ↔ requisitos](../00-requisitos-y-versiones.md#2-versión--requisitos-caracal-20241).

---

## 1. Decisiones de diseño

| Decisión | Elección | Justificación |
|---|---|---|
| Perfiles de ejecución | **Tres perfiles progresivos:** A (todo en uno en 1 VM), B (multinodo en 3 VMs) y C (nodos físicos) | Permite aprender el despliegue sobre un host de laboratorio con Hyper-V antes de pasar a nodos físicos, sin depender de un modelo de hardware concreto |
| Topología objetivo | **Multinodo** (controlador, cómputo, almacenamiento + segundo cómputo opcional) | Reproduce la arquitectura distribuida real y permite practicar fallos por servicio |
| Hipervisor de cómputo | **KVM / QEMU y libvirt** | Hipervisor nativo de referencia para Nova; en despliegues con Kolla corre en el contenedor `nova_libvirt` |
| Versión de OpenStack | **2024.1 Caracal** (⚠️ versión del examen COA **inferida**; estado *Unmaintained*) | Alineada con la evidencia indirecta disponible (ver [Requisitos y versiones](../00-requisitos-y-versiones.md#4-evidencia-sobre-la-versión-evaluada-en-el-examen-coa)); válida solo para laboratorio aislado |
| Herramienta, rama y registro | **Kolla-Ansible**, rama `unmaintained/2024.1` (paquete serie `18.x`), registro condicional (`quay.io/openstack.kolla` por defecto en 2024.1 frente a `docker.io/kolla`) | Fija la versión objetivo en contenedores; ⚠️ `docker_registry` y `docker_namespace` se deciden tras archivar la prueba reproducible del Paso 6 de [M2-2](m2-2-aio-hyperv.md#paso-6--comprobación-de-registros-y-configuración-de-etckollaglobalsyml) |
| Sistema operativo de los nodos | **Ubuntu 22.04 LTS (Jammy)** o **Ubuntu 24.04 LTS (Noble)** | Ambos figuran en la [matriz de soporte 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/support-matrix.html); las imágenes preconstruidas `2024.1-ubuntu-jammy` son compatibles con ambos hosts |
| Mecanismo de red | **ML2 con Open vSwitch** (`neutron_plugin_agent: "openvswitch"`) | Valor por defecto en 2024.1, explícito en `globals.yml`; hace visibles los agentes clásicos L3 y DHCP en `openstack network agent list` |
| Esquema de red | **NIC1 = gestión/API/túnel/almacenamiento (con Internet) · NIC2 = externa/`br-ex` sin IP (aislada)** | Esquema estándar de Kolla-Ansible con 2 NIC por nodo; red externa **plana (`flat`)** sin depender de conmutadores administrables |

> **Matiz obligatorio sobre virtualización anidada (etapa Hyper-V).** Según la documentación oficial
> de Microsoft, la virtualización anidada requiere Windows 11 o Windows Server 2022 o superior (y
> versión de configuración de VM 9.3+) con procesadores AMD, o Windows 10 / Windows Server 2016 o
> superior (versión 8.0+) con procesadores Intel. Además, Microsoft cubre únicamente Hyper-V como
> hipervisor invitado y declara que **otros hipervisores (como KVM) dentro de una VM de Hyper-V no
> están soportados oficialmente**. Aunque en la práctica funciona en muchos equipos, siempre debes
> demostrar que `/dev/kvm` existe dentro de la VM y que Nova emplea `virt_type=kvm` (laboratorio
> M2-1-01 en [M2-1 · Host Hyper-V](m2-1-host-hyperv.md)).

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
        │ Nova sched. │ │  nova_     │ │ Swift        │ │             │
        │ Neutron srv │ │  libvirt)  │ │ (XFS/rings)  │ │ agregados,  │
        │ Agentes red │ │ OVS L2     │ │              │ │ AZ, migrac. │
        │ (L3/DHCP/   │ │            │ │              │ │ y evacuac.  │
        │  metadata)  │ │            │ │              │ │             │
        │ Glance      │ │            │ │              │ │             │
        │ Cinder API  │ │            │ │              │ │             │
        │ Horizon     │ │            │ │              │ │             │
        │ MariaDB     │ │            │ │              │ │             │
        │ RabbitMQ    │ │            │ │              │ │             │
        │ Memcached   │ │            │ │              │ │             │
        │ Placement   │ │            │ │              │ │             │
        └─────────────┘ └────────────┘ └──────────────┘ └─────────────┘
```

### Reparto de servicios por rol

| Nodo | Rol | Servicios principales |
|---|---|---|
| **Nodo 1** | Controlador y red (`control`, `network`) | Keystone, Nova (`api`, `conductor`, `scheduler`), `neutron-server`, agentes de red (`openvswitch`, `L3`, `DHCP`, `metadata`), Glance, Cinder API, Horizon, MariaDB, RabbitMQ, Memcached, Placement |
| **Nodo 2** | Cómputo (`compute`) | `nova-compute` (con libvirt/KVM en el contenedor `nova_libvirt`), `neutron-openvswitch-agent` (capa 2) |
| **Nodo 3** | Almacenamiento (`storage`) | `cinder-volume` (backend LVM sobre `cinder-volumes`) y servicios de **Swift** (discos dedicados XFS + anillos) |
| **Nodo 4** (opcional) | Segundo cómputo (`compute`) | `nova-compute`, `neutron-openvswitch-agent`; pruebas de agregados, zonas de disponibilidad, migración y evacuación |

> **Reparto de agentes de red (ML2/OVS sin DVR).** Con Open vSwitch clásico y DVR desactivado, los
> agentes L3, DHCP y metadatos se ejecutan en los hosts del grupo `network` (el controlador en este
> diseño), mientras que los nodos de cómputo solo ejecutan el agente OVS de capa 2. Con DVR activo
> o con OVN el reparto cambia.

---

## 4. Red

### Esquema de interfaces (2 NIC por nodo)

Según la [guía rápida de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html):

- `network_interface`: interfaz principal para el tráfico de gestión y API.
- `neutron_external_interface`: interfaz dedicada a la red externa de Neutron, **activa y sin
  dirección IP** (Kolla la conecta al puente `br-ex`). Si tuviera una IP asignada, las instancias
  no podrían salir hacia la red externa.
- `kolla_internal_vip_address`: dirección IP **libre** en la subred de gestión para el punto de
  entrada interno. Se mantienen `enable_haproxy: "yes"` y `enable_keepalived: "yes"` porque son
  los **valores por defecto** de la
  [guía rápida *all-in-one*](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html)
  y de la [guía de HAProxy](https://docs.openstack.org/kolla-ansible/2024.1/reference/high-availability/haproxy-guide.html)
  de Kolla-Ansible 2024.1 (consultadas el 2026-12-23; la alternativa de desactivar ambos con `"no"`
  usando la IP de NIC1 queda documentada en [M2-2](m2-2-aio-hyperv.md) Paso 6).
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
| **Almacenamiento** | Misma subred de gestión | NIC1 | Tráfico de Cinder/Swift en laboratorio pequeño |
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
  [M2-1](m2-1-host-hyperv.md) §A.7).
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
| **Controlador** | Sistema operativo, MariaDB, RabbitMQ, Memcached, imágenes de Glance y registros |
| **Cómputo** | Sistema operativo, discos de instancias (`qcow2`) e instantáneas |
| **Almacenamiento** | Sistema operativo, grupo de volúmenes LVM `cinder-volumes` (Cinder) y discos dedicados XFS para Swift |

### Prerrequisito de Cinder con backend LVM

Kolla-Ansible con `enable_cinder_backend_lvm: "yes"` requiere que exista previamente un **grupo de
volúmenes LVM llamado `cinder-volumes`** en el nodo de almacenamiento (o en el nodo único en el
perfil A):

- En **máquinas virtuales (perfiles A y B):** añade un segundo disco virtual dedicado y crea sobre
  él el volumen físico (`pvcreate`) y el grupo de volúmenes `cinder-volumes` (`vgcreate`).
- En **nodos físicos (perfil C):** si dispones de un solo disco físico por nodo, planifica el
  particionado durante la instalación del sistema operativo (una partición o volumen lógico para el
  SO y el espacio restante reservado como PV para el VG `cinder-volumes`). Si dispones de un
  segundo disco físico, dedícalo directamente a `cinder-volumes`.
- **Margen libre:** no llenes al máximo los discos ni ejecutes pruebas prolongadas de escritura
  intensiva sobre almacenamiento compartido.

### Swift en Kolla-Ansible (dentro del alcance ejecutable)

Inicialmente Swift se dejó fuera del alcance ejecutable porque Kolla-Ansible no lo despliega de
forma tan directa como otros servicios: exige dispositivos dedicados con una etiqueta específica y
la construcción previa de los anillos (*rings*). Al incorporar discos adicionales en el nodo de
almacenamiento (y en la VM del Perfil A), **Swift pasa a formar parte del alcance ejecutable** para
cubrir el 100 % de los dominios del examen COA.

- **No utiliza LVM:** LVM (`cinder-volumes`) es requisito exclusivo de **Cinder**. Para **Swift**,
  la [guía oficial de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/swift-guide.html)
  (consultada el 2026-12-22) exige discos o particiones dedicados con tabla **GPT**, nombre de
  partición **`KOLLA_SWIFT_DATA`**, sistema de archivos **XFS** con etiqueta (`d0`, `d1`, `d2`…),
  generación previa de los tres anillos (`object`, `account`, `container`) en
  `/etc/kolla/config/swift/` mediante `swift-ring-builder` y `enable_swift: "yes"` en `globals.yml`.
- **Número de discos y réplicas en un solo nodo (decisión adoptada):** **3 discos dedicados y 3
  réplicas (`replicas = 3`)**, con el tamaño por disco como parámetro configurable (ver
  comparativa didáctica en
  [Requisitos y versiones](../00-requisitos-y-versiones.md#opciones-de-dispositivos-y-réplicas-para-swift-en-un-solo-nodo-de-almacenamiento)).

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

## 6. Seguridad del laboratorio (obligatoria para Caracal *Unmaintained*)

Al usar **2024.1 Caracal** (sin soporte oficial de parches de seguridad), aplica estas medidas sin
excepción:

| Medida | Decisión | Detalle |
|---|---|---|
| Aislamiento de red | **Obligatorio** | Laboratorio privado sin publicación a Internet ni reenvío de puertos |
| Permisos de `passwords.yml` | **`600`** | `/etc/kolla/passwords.yml` legible solo por `root` y excluido del repositorio en `.gitignore` |
| Autenticación SSH | **Solo por clave** | Contraseñas deshabilitadas; nunca versiones claves privadas, `admin-openrc.sh` ni `clouds.yaml` reales |
| Acceso a Horizon y API | **Restringido** | Permitido únicamente desde el host de laboratorio mediante cortafuegos |
| TLS interno/externo de Kolla | **Desactivado por defecto en el lab** | Simplifica el aprendizaje en red aislada; el riesgo se documenta explícitamente y activar TLS queda como mejora opcional |
| Contraseñas únicas | **Obligatorio** | No reutilices ninguna contraseña del laboratorio en cuentas reales |
| Datos de prueba | **Obligatorio** | Usa exclusivamente imágenes y datos sintéticos de estudio, nunca datos reales o sensibles |

---

## 7. Incertidumbres y puntos por confirmar en ejecución

Consulta la tabla consolidada en
[Pendientes y suposiciones](../00-requisitos-y-versiones.md#9-pendientes-y-suposiciones). En
especial, antes de desplegar debes verificar en tu entorno real:

1. Que KVM anidado expone `/dev/kvm` (`kvm_intel` en host Intel o `kvm_amd` en host AMD) y arranca dominios QEMU con aceleración `-accel kvm` verificada (`info kvm` → `kvm support: enabled`).
2. Qué registro sirve las etiquetas `2024.1-ubuntu-jammy` mediante la prueba reproducible en `quay.io/openstack.kolla` y `docker.io/kolla` (Paso 6 de M2-2) y la posterior descarga real con `kolla-ansible pull`.
3. El comportamiento en ejecución de `enable_haproxy: "yes"` y `enable_keepalived: "yes"` (valores
   por defecto en 2024.1) con `kolla_internal_vip_address` en un solo controlador.
4. La visibilidad real desde el host de laboratorio hacia la red externa (`lab-provider` o
   conmutador 2).

---

## 8. Referencias

- [Requisitos y versiones](../00-requisitos-y-versiones.md) — tabla «Versión ↔ requisitos» y perfiles genéricos
- [Kolla-Ansible 2024.1 — support matrix](https://docs.openstack.org/kolla-ansible/2024.1/user/support-matrix.html)
- [Kolla-Ansible 2024.1 — quickstart](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html)
- [Microsoft — Enable nested virtualization](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/enable-nested-virtualization)
