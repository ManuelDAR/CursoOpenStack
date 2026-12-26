# Requisitos y versiones

Matriz central de requisitos y versiones del laboratorio. **Toda versión debe quedar registrada**
para que el entorno sea reproducible y para explicar cualquier diferencia si el examen oficial
evalúa una versión distinta. El resto de documentos del repositorio enlaza a la tabla
[Versión ↔ requisitos](#2-versión--requisitos-caracal-20241) en lugar de repetir cifras.

> 🟦 **Estado: propuesto.** Los valores de esta matriz corresponden a decisiones de diseño
> contrastadas con documentación oficial en las fechas indicadas. Las comprobaciones dependientes
> de ejecución quedan pendientes hasta las fases E2/E3 y se actualizarán aquí con la salida real
> registrada en `evidencias/`. Consulta las fuentes con URL y fecha en
> [Referencias oficiales](referencias/referencias-oficiales.md).

---

## 1. Requisitos genéricos de hardware y perfiles de laboratorio

Este curso no depende de ningún modelo de equipo concreto. Cualquier equipo que cumpla los
requisitos técnicos siguientes puede alojar el laboratorio.

### Requisitos mínimos comunes

- **Procesador:** arquitectura `x86_64` con extensiones de virtualización por hardware
  (**Intel VT-x** o **AMD-V/SVM**) **habilitadas en BIOS/UEFI**. Comprobación en Linux:
  `grep -Ec '(vmx|svm)' /proc/cpuinfo` (debe devolver un valor mayor que cero) y `kvm-ok`
  (paquete `cpu-checker`).
- **Host de laboratorio virtual (etapa 1, opcional):** sistema Windows con el rol **Hyper-V**
  habilitado. Según la documentación oficial de Microsoft (consultada el 2026-12-22):
  - Con procesador **AMD**, se exige **Windows 11 o Windows Server 2022 o superior** y versión de
    configuración de máquina virtual **9.3 o superior** para exponer virtualización anidada.
  - Con procesador **Intel**, se exige **Windows 10 o Windows Server 2016 o superior** y versión de
    configuración **8.0 o superior**.
  - **Matiz obligatorio sobre KVM anidado:** la documentación oficial de Microsoft cubre la
    virtualización anidada únicamente con Hyper-V como hipervisor invitado e indica expresamente
    que **otros hipervisores (como KVM) dentro de una VM de Hyper-V no están soportados
    oficialmente**. En la práctica KVM sobre Hyper-V funciona en muchos entornos, pero queda fuera
    del soporte del fabricante y debes verificar siempre que `/dev/kvm` existe dentro de la VM y
    que Nova utiliza `virt_type=kvm` (laboratorio M2-1-01 en
    [M2-1 · Host Hyper-V](02-laboratorio/m2-1-host-hyperv.md)).
- **Red por nodo:** al menos **dos interfaces de red** (físicas o virtuales) por cada nodo de
  OpenStack:
  - **NIC1 (gestión/API/túnel/almacenamiento):** conectividad hacia la red de gestión y acceso a
    Internet para descargar paquetes e imágenes.
  - **NIC2 (externa/proveedor):** interfaz activa **sin dirección IP**, dedicada al puente externo
    de Neutron (`br-ex`) sobre una red aislada.
- **Almacenamiento para Cinder y Swift (requisitos distintos):**
  - **Cinder (bloques):** disco secundario o partición dedicada con espacio suficiente para crear un
    **grupo de volúmenes LVM** llamado `cinder-volumes` antes del despliegue.
  - **Swift (objetos):** **no** usa LVM; Kolla-Ansible exige discos o particiones dedicados con
    tabla GPT, nombre de partición `KOLLA_SWIFT_DATA`, sistema de archivos **XFS** con etiqueta
    (`d0`, `d1`, …) y construcción previa de anillos (*rings*) mediante `swift-ring-builder` (ver
    comparativa de réplicas más abajo).
- **Regla general de dimensionamiento:** deja siempre memoria RAM, hilos de CPU y espacio en disco
  libres en el host para el sistema operativo, la caché de página y la estabilidad general. Nunca
  asignes el 100 % de los recursos del host a las máquinas virtuales ni a los servicios, ni ejecutes
  el laboratorio a la vez que otras cargas pesadas.

### Perfiles de laboratorio

Los mínimos parten de la [guía rápida de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html)
(2 interfaces de red, 8 GB de RAM y 40 GB de disco libre por nodo, consultada el 2026-12-22). Los
valores recomendados y el reparto por rol son **estimaciones a validar** durante la ejecución real
en E2/E3:

| Perfil | Topología | Rol / Nodo | Mínimo (guía rápida 2024.1) | Recomendado (estimación a validar) | Almacenamiento |
|---|---|---|---|---|---|
| **A · Todo en uno (*all-in-one*)** | 1 VM en el host de laboratorio | Control + cómputo + red + Cinder + Swift | 8 GB RAM, 40 GB disco, 2 NIC | 16–20 GB RAM, 6–8 vCPU | Disco de SO (≥ 80–100 GB) + disco dedicado para Cinder LVM `cinder-volumes` (≥ 40–60 GB) + **3 discos dedicados para Swift** (XFS, 3 réplicas; tamaño como parámetro genérico, p. ej. ≥ 10–20 GB cada uno) |
| **B · Multinodo virtual** | 3 VMs (+ 1 VM de cómputo opcional) | Controlador + red | 8 GB RAM, 40 GB disco, 2 NIC | 12–16 GB RAM, 4–6 vCPU | ≥ 60–100 GB |
| **B · Multinodo virtual** | 3 VMs (+ 1 VM de cómputo opcional) | Cómputo 1 (y cómputo 2 opcional) | 8 GB RAM, 40 GB disco, 2 NIC | 8–12 GB RAM, 4–6 vCPU | ≥ 60–100 GB (SO e instancias) |
| **B · Multinodo virtual** | 3 VMs (+ 1 VM de cómputo opcional) | Almacenamiento (Cinder + Swift) | 8 GB RAM, 40 GB disco, 2 NIC | 6–8 GB RAM, 2–4 vCPU | ≥ 40–60 GB SO + disco para Cinder `cinder-volumes` + **3 discos dedicados para Swift** (XFS, 3 réplicas) |
| **C · Nodos físicos** | 3 nodos físicos mínimos (+ 4.º nodo opcional como segundo cómputo) | Controlador / Cómputo / Almacenamiento | 8 GB RAM, 40 GB disco, 2 NIC por nodo | ≥ 16–32 GB RAM por nodo (dejando margen libre para el host), CPU multinúcleo con VT-x/AMD-V | En el nodo de almacenamiento: disco de SO + disco/partición para Cinder LVM + **3 discos físicos dedicados para Swift** (XFS, 3 réplicas) |

### Opciones de dispositivos y réplicas para Swift en un solo nodo de almacenamiento

La [guía de Swift de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/swift-guide.html)
y la [documentación oficial de Swift 2024.1](https://docs.openstack.org/swift/2024.1/) (consultadas
el 2026-12-22) utilizan **3 réplicas por defecto** (`swift-ring-builder … create 10 3 1`), lo que
exige **al menos 3 dispositivos independientes** (idealmente en nodos o zonas distintos) para que el
algoritmo de anillos coloque cada réplica en un dispositivo diferente. Al operar con **un único
nodo de almacenamiento** (Perfil A o nodo `storage01` único en Perfiles B/C) no existe redundancia
física entre nodos.

> **Decisión adoptada para el laboratorio:** **Opción 1 — 3 discos dedicados y 3 réplicas
> (`replicas = 3`)**, con `-SwiftDiskCount 3` como valor por defecto en los scripts y el tamaño por
> disco como parámetro configurable (sin cifras ligadas a un equipo concreto). La comparativa se
> conserva como referencia didáctica:

| Criterio | Opción 1 · 3 discos pequeños y 3 réplicas (`replicas = 3`) | Opción 2 · 1 disco pequeño y 1 réplica (`replicas = 1`) |
|---|---|---|
| **Dispositivos necesarios** | 3 discos virtuales o físicos dedicados (p. ej. 10–20 GB cada uno: `d0`, `d1`, `d2`) | 1 disco virtual o físico dedicado (p. ej. 20 GB: `d0`) |
| **Comandos de anillo (`swift-ring-builder`)** | Coincide exactamente con el ejemplo oficial de Kolla-Ansible (`create 10 3 1` con `d0`, `d1`, `d2`) | Se ajusta el número de réplicas a `1` (`create 10 1 1` con `d0`) |
| **Espacio útil frente a espacio asignado** | Cada objeto se escribe tres veces (capacidad útil ≈ 1/3 del total; p. ej. 3 × 10 GB ≈ 10 GB útiles) | Capacidad útil del 100 % (sin copias redundantes) |
| **Qué se gana** | Reproduce el flujo estándar de anillos con 3 réplicas y replicación entre dispositivos distintos; permite observar el comportamiento real de `swift-ring-builder` con múltiples discos | Menos discos virtuales que gestionar y menor consumo de disco e I/O en el host de laboratorio |
| **Qué se pierde** | No ofrece tolerancia real a caída del nodo (los 3 discos viven en el mismo nodo/host) y triplica la escritura en disco | Pierde la experiencia práctica de gestionar múltiples dispositivos/réplicas en el anillo y cualquier daño al único disco supone pérdida inmediata del objeto |

> **Nota sobre un cuarto nodo físico o VM adicional:** un único nodo adicional no proporciona alta
> disponibilidad del plano de control (MariaDB/Galera y RabbitMQ requieren quórum de tres nodos de
> control). Úsalo como **segundo nodo de cómputo** para practicar agregados de hosts (*host
> aggregates*), zonas de disponibilidad (*availability zones*), migración y evacuación.

---

## 2. Versión ↔ requisitos (Caracal 2024.1)

Tabla única de referencia para todo el repositorio (verificada el **2026-12-22** salvo donde se
indica «⚠️ No verificado»):

| Componente | Valor para Caracal (2024.1) | Fuente | Estado |
|---|---|---|---|
| **Release OpenStack** | **2024.1 Caracal** (publicada el 2024-04-03; ciclo en estado *Unmaintained*) | [releases.openstack.org](https://releases.openstack.org/) | ⚠️ Objetivo **inferido** para el examen COA (ver §4) |
| **Rama de Kolla-Ansible** | `unmaintained/2024.1` (`stable/2024.1` ya no existe; comprobado con `git ls-remote` el 2026-12-22) | `opendev.org/openstack/kolla-ansible` y [releases.openstack.org](https://releases.openstack.org/caracal/) | 📘 Verificado en repositorio remoto; 🟦 instalación pendiente de ejecución |
| **Versión de Kolla-Ansible (paquete)** | Serie **`18.x`** (`18.0.0` a `18.8.0` registradas en 2024.1) | [releases.openstack.org/caracal](https://releases.openstack.org/caracal/) | 📘 Contrastado (2026-12-22) |
| **`ansible-core`** | `ansible-core>=2.15,<2.16.99` (Ansible 8–9; en hosts con Python 3.12 fijar `>=2.16,<2.16.99`), siempre en `venv` | [Notas de versión Kolla-Ansible 2024.1](https://docs.openstack.org/releasenotes/kolla-ansible/2024.1.html) y [guía rápida 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html) | 📘 Contrastado (2026-12-22) |
| **Python del controlador** | `>= 3.8` (`setup.cfg`); versión de Python 3 del SO soportado (**3.10** en Ubuntu 22.04; **3.12** en Ubuntu 24.04) | [Kolla-Ansible 2024.1 quickstart](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html) | 📘 Contrastado (2026-12-22) |
| **SO del host** | **Ubuntu 22.04 LTS (Jammy)** y **Ubuntu 24.04 LTS (Noble)** figuran ambos en la matriz oficial (también Debian 11/12, Rocky Linux 9, CentOS Stream 9 y openEuler 22.03). Las imágenes preconstruidas disponibles son Jammy (`2024.1-ubuntu-jammy`), compatibles con ambos hosts | [Kolla-Ansible 2024.1 support matrix](https://docs.openstack.org/kolla-ansible/2024.1/user/support-matrix.html) | 📘 Contrastado (2026-12-22) |
| **Hipervisor y libvirt** | KVM / QEMU + libvirt (en contenedor `nova_libvirt` en cómputo; en nodo de pruebas: `libvirt-daemon` **10.0.0** en Ubuntu 24.04 o **8.0.0** en Ubuntu 22.04) | [packages.ubuntu.com](https://packages.ubuntu.com/) | 📘 Contrastado (2026-12-22); 🟦 verificación local pendiente |
| **Registro e imágenes de contenedor** | La guía rápida 2024.1 documenta `quay.io/openstack.kolla` por defecto; al estar Caracal *Unmaintained*, la elección definitiva entre `quay.io/openstack.kolla` y `docker.io/kolla` (o `kolla-build` local) es **condicional** hasta archivar desde la VM la prueba reproducible del Paso 6 de M2-2 (`<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`) | [Quickstart 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html) y Paso 6 de [M2-2](02-laboratorio/m2-2-aio-hyperv.md) | ⚠️ Pendiente de evidencia en la VM y `kolla-ansible pull` en E2a |
| **Motor de contenedores** | **Docker** por defecto (`kolla_container_engine: "docker"`); **Podman** soportado (`kolla_container_engine: "podman"`) | [Kolla-Ansible 2024.1 container engine](https://docs.openstack.org/kolla-ansible/2024.1/reference/deployment-and-bootstrapping/container-engine.html) | 📘 Contrastado (2026-12-22) |
| **Mecanismo de red (ML2)** | **Open vSwitch (`openvswitch`)** por defecto y explícito en `globals.yml` (`neutron_plugin_agent: "openvswitch"`); `ovn` y `linuxbridge` como alternativas | [Kolla-Ansible 2024.1 Neutron](https://docs.openstack.org/kolla-ansible/2024.1/reference/networking/neutron.html) | 📘 Contrastado (2026-12-22) |
| **Cliente OpenStack** | `python-openstackclient` **`6.6.0` / `6.6.1`** (instalar en `venv` con `-c https://releases.openstack.org/constraints/upper/2024.1`) | [releases.openstack.org/caracal](https://releases.openstack.org/caracal/) y [quickstart 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html) | 📘 Contrastado (2026-12-22) |
| **Mínimos de la guía rápida** | **2 NIC**, **8 GB de RAM**, **40 GB de disco libre** por nodo | [Kolla-Ansible 2024.1 quickstart](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html) | 📘 Contrastado (2026-12-22) |
| **Navegador (examen COA)** | Chrome o Chromium actualizado | [openstack.org/coa](https://www.openstack.org/coa/) | 📘 Contrastado (2026-12-17) |

---

## 3. Implicaciones técnicas de desplegar 2024.1 Caracal

Cada punto recoge su fuente y fecha de consulta o el aviso «⚠️ No verificado».

### 3.1 Estado *Unmaintained* y mitigación de riesgos

Caracal (`2024.1`) finalizó su periodo de mantenimiento activo y pasó a estado ***Unmaintained***
(fuente: [releases.openstack.org](https://releases.openstack.org/), consultada el 2026-12-22). Esto
implica que la rama **no recibe parches de seguridad oficiales** ni correcciones garantizadas por
los equipos de mantenimiento principales.

- **Dónde es aceptable:** exclusivamente en un laboratorio de estudio aislado para preparar las
  competencias del COA. **No es apto para entornos de producción ni para datos reales.**
- **Mitigaciones obligatorias del laboratorio:**
  1. Mantener el entorno completamente aislado y **nunca exponer Horizon ni las API a Internet**.
  2. Restringir el acceso desde la red local únicamente al host de laboratorio y usar SSH solo con
     clave pública.
  3. Usar contraseñas generadas exclusivamente para el laboratorio (`kolla-genpwd`, archivo
     `/etc/kolla/passwords.yml` con permisos `600` y fuera del repositorio), sin reutilizarlas en
     ninguna cuenta personal o profesional.
  4. No alojar datos personales, confidenciales ni servicios reales dentro de la nube de prácticas.

### 3.2 Sistema operativo del host y correspondencia de imágenes

En la [matriz de soporte de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/support-matrix.html)
(consultada el 2026-12-22) figuran como sistemas operativos de host soportados **tanto Ubuntu 22.04
LTS (Jammy) como Ubuntu 24.04 LTS (Noble)**, además de Debian 11/12, Rocky Linux 9, CentOS Stream 9
y openEuler 22.03.

- **Correspondencia con imágenes preconstruidas (⚠️ pendiente de confirmar en la VM):** la base
  Ubuntu por defecto en Kolla-Ansible 2024.1 es **`2024.1-ubuntu-jammy`**. Comprueba qué registro
  (`quay.io/openstack.kolla` o `docker.io/kolla`) sirve las etiquetas `2024.1-*` mediante la prueba
  reproducible del Paso 6.1 de [M2-2](02-laboratorio/m2-2-aio-hyperv.md#paso-6--comprobación-de-registros-y-configuración-de-etckollaglobalsyml)
  antes de fijar `docker_registry` y `docker_namespace`.
- **Implicación práctica para E2a:** tanto **Ubuntu 24.04 LTS (Noble)** (Python 3.12, `libvirt-daemon`
  `10.0.0`) como **Ubuntu 22.04 LTS (Jammy)** (Python 3.10, `libvirt-daemon` `8.0.0`) pueden usar
  las imágenes `2024.1-ubuntu-jammy` por defecto (sin declarar `kolla_base_distro_version: "noble"`).
  La propia matriz oficial indica que para mejores resultados conviene hacer coincidir la
  distribución del host con la base de contenedores, por lo que **Ubuntu 22.04 LTS** ofrece
  correspondencia exacta 1:1 con `2024.1-ubuntu-jammy` y **Ubuntu 24.04 LTS** sigue siendo host
  soportado usando esas mismas imágenes Jammy por defecto (fijando `ansible-core>=2.16,<2.16.99` por
  Python 3.12).

### 3.3 Kolla-Ansible, Ansible y entorno virtual (`venv`)

- **Rama y paquete:** la serie de `kolla-ansible` correspondiente a `2024.1` es **`18.x`**
  (`18.0.0` a `18.8.0`, fuente: [releases.openstack.org/caracal/](https://releases.openstack.org/caracal/),
  consultada el 2026-12-22). La rama remota verificada con `git ls-remote` en OpenDev es
  **`unmaintained/2024.1`** (`stable/2024.1` ya no existe).
- **Rango de Ansible:** las [notas de versión de Kolla-Ansible 2024.1](https://docs.openstack.org/releasenotes/kolla-ansible/2024.1.html)
  y la [guía rápida 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html)
  (consultadas el 2026-12-22) fijan **`ansible-core>=2.15,<2.16.99`** (Ansible 8 o 9). En Ubuntu
  24.04 (Python 3.12) fija `ansible-core>=2.16,<2.16.99`.
- **Entorno virtual obligatorio:** instala siempre `kolla-ansible`, `ansible-core` y
  `python-openstackclient` dentro de un entorno virtual de Python (`python3 -m venv`), nunca con
  `pip` a nivel de sistema (en Ubuntu 24.04 además lo bloquea PEP 668). Consulta la
  [guía de entornos virtuales de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/virtual-environments.html)
  (2026-12-22).

### 3.4 Imágenes de contenedor (verificación obligatoria de registros en el Paso 6)

- **Registro documentado por defecto en 2024.1:** la
  [guía rápida de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html)
  y `ansible/group_vars/all.yml` (consultados el 2026-12-23/24) apuntan por defecto a
  **`quay.io/openstack.kolla`**.
- **Por qué debe comprobarse antes de configurar `globals.yml` (⚠️ no darlo por cerrado sin
  evidencia de la VM):** al haber pasado Caracal a estado *Unmaintained*, la disponibilidad real de
  etiquetas `2024.1-*` en `quay.io/openstack.kolla` frente al registro heredado
  `docker.io/kolla` puede cambiar sin aviso. Antes de fijar `docker_registry` y `docker_namespace`
  en `/etc/kolla/globals.yml`, ejecuta la prueba reproducible sobre **ambos registros** (`keystone`
  y `swift-base`) en el Paso 6.1 de
  [M2-2](02-laboratorio/m2-2-aio-hyperv.md#paso-6--comprobación-de-registros-y-configuración-de-etckollaglobalsyml)
  y archiva la salida en `evidencias/m2/<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`.
- **Decisión condicional:** si `quay.io/openstack.kolla` devuelve `2024.1-ubuntu-jammy`, mantén el
  valor por defecto; si devuelve lista vacía y `docker.io/kolla` sí dispone de
  `2024.1-ubuntu-jammy`, configura `docker_registry: "docker.io"` y `docker_namespace: "kolla"`; si
  ninguno sirve etiquetas `2024.1-*`, recurre a `kolla-build` local sobre `unmaintained/2024.1`.
  Registra siempre los *digests* reales tras ejecutar `kolla-ansible pull` en E2a.

### 3.5 Motor de contenedores

- El motor por defecto de Kolla-Ansible 2024.1 es **Docker** (`kolla_container_engine: "docker"`).
- **Podman** está soportado oficialmente en `2024.1` (`kolla_container_engine: "podman"`), incluso
  con soporte para migración entre Docker y Podman (fuente: [Kolla-Ansible 2024.1 container engine](https://docs.openstack.org/kolla-ansible/2024.1/reference/deployment-and-bootstrapping/container-engine.html)
  y [notas de versión 2024.1](https://docs.openstack.org/releasenotes/kolla-ansible/2024.1.html),
  consultadas el 2026-12-22). El laboratorio mantiene **Docker** por ser el valor por defecto.

### 3.6 Mecanismo de red (ML2/OVS) e implementación de referencia

- En Kolla-Ansible 2024.1, el mecanismo ML2 por defecto es **Open vSwitch** y se controla mediante
  la variable **`neutron_plugin_agent: "openvswitch"`** en `/etc/kolla/globals.yml` (alternativas:
  `ovn` y `linuxbridge`; fuente: [Kolla-Ansible 2024.1 Neutron](https://docs.openstack.org/kolla-ansible/2024.1/reference/networking/neutron.html),
  consultada el 2026-12-22).
- Esta elección se declara **explícitamente** en `globals.yml` y coincide con la implementación de
  referencia utilizada en los cursos de preparación COA de Mirantis (Open vSwitch para capa 2, LVM
  para almacenamiento de bloques y KVM/QEMU como hipervisor; fuente: [Mirantis Training](https://training.mirantis.com/),
  consultada el 2026-12-22).
- Con OVS clásico y DVR desactivado, los agentes L3, DHCP y metadatos corren en el grupo `network`
  (el nodo controlador en nuestro diseño) y son visibles en `openstack network agent list`.

### 3.7 Cliente de línea de comandos (`python-openstackclient`)

- La versión de `python-openstackclient` alineada con OpenStack **2024.1 Caracal** es **`6.6.0`**
  (con actualización menor **`6.6.1`**; fuente: [releases.openstack.org/caracal/](https://releases.openstack.org/caracal/),
  consultada el 2026-12-22).
- Instálalo dentro del entorno virtual aplicando las restricciones oficiales de Caracal según la
  [guía rápida 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html):
  `pip install python-openstackclient -c https://releases.openstack.org/constraints/upper/2024.1`.

### 3.8 Keystone y políticas RBAC en 2024.1 Caracal

- Keystone define los roles por defecto **`admin`**, **`member`** y **`reader`** (además de los
  roles `manager` y `service` dentro de la iniciativa comunitaria *Consistent and Secure Default
  RBAC*) junto con los alcances (*scopes*) de **sistema**, **dominio** y **proyecto** (fuente:
  [Keystone 2024.1](https://docs.openstack.org/keystone/2024.1/admin/tokens-overview.html),
  consultada el 2026-12-22).
- Estado de la aplicación por defecto de las nuevas políticas (`[oslo_policy] enforce_new_defaults`
  y `enforce_scope`) en **2024.1 Caracal** para los servicios del examen (fuente: documentación y
  notas de versión `2024.1` en `docs.openstack.org`, consultada el 2026-12-22):
  - **Nova:** `enforce_new_defaults = True` y `enforce_scope = True` **por defecto** (desde 2023.1
    Antelope).
  - **Keystone, Neutron, Cinder y Glance:** mantienen `enforce_new_defaults = False` **por defecto**
    en `2024.1` (las reglas antiguas deprecadas siguen evaluándose como respaldo salvo activación
    explícita).
  - **Swift:** utiliza su propio modelo de listas de control de acceso (ACL) y *middleware* de
    autenticación con Keystone en lugar de `oslo.policy` con `enforce_new_defaults`.

---

## 4. Evidencia sobre la versión evaluada en el examen COA

No existe una declaración textual oficial en la página de OpenInfra ni en el *Candidate Handbook*
v3.0 (vigente desde 2025-08-14) que indique explícitamente qué versión de OpenStack evalúa el
examen COA. La decisión de trabajar sobre **2024.1 Caracal** se apoya en pistas indirectas
convergentes:

| Pista | Qué indica | Fuerza de la evidencia |
|---|---|---|
| Página oficial del COA ([openstack.org/coa](https://www.openstack.org/coa/)) | Bajo «OpenStack release being tested» muestra una imagen identificativa de Caracal 2024.1 (observación del autor el 2026-12-17) | Media: elemento gráfico sin texto explícito |
| Mirantis OS220 y OS250 ([training.mirantis.com](https://training.mirantis.com/)) | El título de ambos cursos incluye «(Caracal)» y sus páginas indican que preparan para el examen COA (consultadas el 2026-12-17 y el 2026-12-22) | Media: proveedor externo de formación, no la especificación del examen |
| Mirantis OS100 ([training.mirantis.com](https://training.mirantis.com/)) | El texto de la página no especifica versión | No aporta |
| Consulta enviada a `cert@openstack.org` | Correo enviado el **2026-12-20** solicitando confirmación de la versión vigente, **sin respuesta a la fecha de este documento** | Pendiente de respuesta oficial |

**Conclusión:** la versión evaluada en el examen se clasifica como **Inferida (2024.1 Caracal)**,
**no como Verificada**.

| Aspecto | Valor | Estado |
|---|---|---|
| Versión objetivo del laboratorio | **2024.1 Caracal** (publicada el 2024-04-03; estado *Unmaintained*) | 🟦 Decisión basada en evidencia indirecta |
| Rama de despliegue | `unmaintained/2024.1` (paquete `kolla-ansible` serie `18.x`) | 🟦 Propuesto |
| Versión evaluada en el examen COA | **2024.1 Caracal (inferida)** — consulta enviada a OpenInfra (2026-12-20) sin respuesta | ⚠️ **Inferida** |

### Diferencias de CLI y Horizon frente a la inferencia (2024.1 Caracal)

Tabla reservada para completarse **exclusivamente con evidencia** al ejecutar el laboratorio sobre
Caracal o si OpenInfra confirma una versión distinta:

| Aspecto | Versión confirmada por OpenInfra (⚠️ sin respuesta) | Inferencia actual (2024.1 Caracal) | Evidencia |
|---|---|---|---|
| Creación de instancias (`openstack server create`) | — | `openstack server create …` | ⏳ |
| Autenticación (`admin-openrc.sh` vs `clouds.yaml`) | — | Ambos admitidos (`post-deploy` genera `clouds.yaml` y `admin-openrc.sh`) | ⏳ |
| Políticas de acceso (`policy.yaml`) | — | `policy.yaml`; Nova aplica `enforce_new_defaults=True` por defecto | ⏳ |
| Roles por defecto y alcance (*scope*) | — | `admin`, `member`, `reader` | ⏳ |
| Flujo de Horizon para lanzar una instancia | — | Pendiente de documentar tras E3 | ⏳ |

> **Regla de citación:** enlaza siempre la documentación de la versión del laboratorio
> (`https://docs.openstack.org/<servicio>/2024.1/`), **nunca** `/latest/`.

### Registro de verificación documental

| Fecha | Fuente | Dato verificado |
|---|---|---|
| 2026-07-29 | <https://www.openstack.org/coa/requirements/> | Dominios y pesos iniciales del examen COA |
| 2026-12-17 | <https://www.openstack.org/coa/> | Formato (3 h, 400 USD, sin repetición incluida, vigencia 36 meses, proctorizado en línea) e imagen de Caracal bajo «OpenStack release being tested» sin texto explícito |
| 2026-12-17 | <https://training.mirantis.com/> | Cursos Mirantis OS220 y OS250 referenciados a Caracal como preparación para el COA |
| 2026-12-22 | <https://www.openstack.org/assets/coa/The-OpenStack-Foundation-Certification-Candidate-Handbook.pdf> | Candidate Handbook v3.0 (vigente desde 2025-08-14) consultado; SHA-256 `DE0DD7BEB3899688A57AE8DEF1DD3EAB2C93C9617EDED3D834F72FF41C7A45D6` (copia local excluida de Git mediante `local-*`); no indica textualmente la versión de OpenStack evaluada |
| 2026-12-22 | <https://www.openstack.org/software/project-navigator/openstack-components/> | Catálogo activo verificado directamente; Murano, Searchlight, Senlin, Monasca y Vitrage retirados/fuera de catálogo activo |
| 2026-12-22 | <https://www.openstack.org/marketplace/training/centre-for-development-of-advanced-computing/c-dac-training-for-openstack/> | URL oficial del programa C-DAC registrada en referencias complementarias |
| 2026-12-22 | <https://releases.openstack.org/caracal/> y `opendev.org/openstack/kolla-ansible` | Caracal 2024.1 publicada el 2024-04-03, estado *Unmaintained*; rama verificada `unmaintained/2024.1`; `kolla-ansible` serie `18.x`; `python-openstackclient` `6.6.0`/`6.6.1` |
| 2026-12-24 | <https://quay.io/organization/openstack.kolla> y <https://hub.docker.com/u/kolla> | Registro por defecto documentado en 2024.1 (`quay.io/openstack.kolla`) y registro heredado (`docker.io/kolla`); ⚠️ la disponibilidad de etiquetas `2024.1-*` queda pendiente de archivar desde la VM en `evidencias/m2/<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md` |
| 2026-12-22 | <https://docs.openstack.org/kolla-ansible/2024.1/user/support-matrix.html> | Hosts Ubuntu soportados en 2024.1: Ubuntu 22.04 (Jammy) y Ubuntu 24.04 (Noble) |
| 2026-12-22 | <https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/swift-guide.html> | Swift en Kolla 2024.1: GPT `KOLLA_SWIFT_DATA`, XFS (`d0`/`d1`/`d2`), anillos con `swift-ring-builder`, `enable_swift: "yes"` |
| 2026-12-23 | <https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html>, `operating-kolla.html` y `reference/high-availability/haproxy-guide.html` | Mínimos (2 NIC, 8 GB RAM, 40 GB disco); registro documentado `quay.io/openstack.kolla`; HAProxy y Keepalived activados por defecto incluso en *all-in-one* con VIP libre en `kolla_internal_vip_address` (alternativa: desactivar ambos con `"no"`); subcomandos `bootstrap-servers`, `prechecks`, `pull`, `deploy`, `post-deploy`, `destroy` |
| 2026-12-22 | <https://docs.openstack.org/releasenotes/kolla-ansible/2024.1.html> | Rango `ansible-core>=2.15,<2.16.99` (Ansible 8–9); Docker por defecto y Podman soportado |
| 2026-12-22 | <https://docs.openstack.org/kolla-ansible/2024.1/reference/networking/neutron.html> | Variable `neutron_plugin_agent: "openvswitch"` (valor por defecto en 2024.1) |
| 2026-12-22 | <https://docs.openstack.org/nova/2024.1/> y docs de servicios `2024.1` | `enforce_new_defaults` por defecto `True` en Nova y `False` en Keystone, Neutron, Cinder y Glance; Placement extraído en Stein y separado en Train; `os-hypervisors/statistics` eliminado en microversión 2.88 |
| 2026-12-22 | <https://www.openstack.org/coa/requirements/> | Lista oficial de tareas por dominio; Heat, Octavia y Ceilometer/Aodh no forman parte del examen COA |
| 2026-12-22 | <https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/enable-nested-virtualization> y `setup-nat-network` | Requisitos de anidación AMD/Intel, falta de soporte oficial para otros hipervisores, límite de una sola red `NetNat` por host y restricciones de checkpoints/memoria dinámica |
| 2026-12-22 | <https://packages.ubuntu.com/> | `libvirt-daemon` `8.0.0` en Ubuntu 22.04 (Jammy) y `10.0.0` en Ubuntu 24.04 (Noble) |
| 2026-12-22 | <https://csrc.nist.gov/pubs/sp/800/145/final> | NIST SP 800-145 (septiembre de 2011): 5 características esenciales, 3 modelos de servicio, 4 modelos de despliegue |
| 2026-12-24 | `curl -IL` a <https://releases.openstack.org/constraints/upper/2024.1> | Responde `301 Moved Permanently` → `https://opendev.org/openstack/requirements/raw/branch/unmaintained/2024.1/upper-constraints.txt` (`200 OK`, `text/plain`) |
| 2026-12-24 | `tools/kolla-ansible` y `ansible-collection-kolla` (`unmaintained/2024.1`) | `kolla-ansible` no acepta `-K` directo; pasa argumentos a `ansible-playbook` vía `EXTRA_OPTS` (`EXTRA_OPTS="--ask-become-pass"`). El rol `openstack.kolla.docker` instala `docker-ce` desde `https://download.docker.com/linux/ubuntu` (`/etc/apt/sources.list.d/docker.sources`) y configura `"bridge": "none"` e `"iptables": false` en `/etc/docker/daemon.json` |
| 2026-12-24 | <https://www.qemu.org/docs/master/system/invocation.html>, `monitor.html` y <https://download.cirros-cloud.net/0.6.2/MD5SUMS> | QEMU `-accel kvm` en solitario falla explícitamente sin retroceder a TCG; `-nographic` multiplexa consola y monitor (`Ctrl+A c`), `info kvm` e `info accelerators` confirman aceleración; CirrOS 0.6.2 publica `MD5SUMS` (sin `SHA256SUMS`) |

*Actualiza esta tabla cada vez que vuelvas a verificar un dato.*

---

## 5. Dominios y pesos del examen COA

Fuente: [COA exam requirements](https://www.openstack.org/coa/requirements/) (consultada el
2026-12-22).

| Dominio | Peso | Servicio |
|---|---|---|
| Compute | **35 %** | Nova |
| Networking | **30 %** | Neutron |
| Identity | **15 %** | Keystone |
| Block Storage | **10 %** | Cinder |
| Object Storage | **5 %** | Swift |
| Image Management | **5 %** | Glance |

**Implicación directa en la planificación del laboratorio:** Compute y Networking suman el 65 % de
la evaluación, y **los seis dominios (incluido Swift)** quedan dentro del alcance ejecutable del
laboratorio para cubrir el 100 % de los objetivos del COA. Para contrastar temas complementarios de
formación externa frente a esta lista oficial, consulta
[Mirantis frente al examen COA](referencias/mirantis-vs-coa.md).

---

## 6. Diferencias entre el temario C-DAC y el examen oficial

El temario formativo del programa C-DAC (*C-DAC Training for OpenStack*, ver
[Referencias oficiales](referencias/referencias-oficiales.md#4-referencias-complementarias-no-oficiales))
y la especificación oficial del examen COA coinciden en gran medida, pero no son idénticos:

| Aspecto | Programa formativo C-DAC | Examen oficial COA |
|---|---|---|
| Duración | 20 h (6 teóricas + 14 prácticas) + 6 h de simulacro | 3 h de examen |
| Despliegue de KVM | Módulo explícito | No se evalúa como dominio |
| Instalación de OpenStack | Módulo explícito | No se evalúa como dominio |
| API de OpenStack | Módulo explícito (1 h) | Se presupone el manejo de CLI y Horizon |
| Swift | Incluido en almacenamiento de objetos y bloques | Solo **5 %** del examen |
| Experiencia previa | Prerrequisitos: Linux, redes, centro de datos | Se sugieren unos 6 meses operando una nube |
| Certificación | Certificado de participación de C-DAC; la tasa COA se abona aparte a OpenInfra | Certificación oficial COA de OpenInfra |

**Decisión de alcance:** este repositorio conserva los módulos de despliegue por su valor formativo
y probatorio, y alinea todos los módulos de administración (M3–M12) con los dominios y pesos
oficiales del COA.

---

## 7. Herramientas en el host de laboratorio

| Herramienta | Uso | Estado |
|---|---|---|
| **Git** | Control de versiones del repositorio | 🟦 Requisito del host |
| **Hyper-V** (rol de Windows) | Hipervisor opcional para los perfiles A y B (etapa 1) | 🟦 Habilitar y verificar en E2a (requiere confirmación) |
| **PowerShell** | Scripts del laboratorio Hyper-V (`scripts/hyperv/`) | 🟦 Pendiente de validar |
| **Cliente SSH** | Acceso a los nodos del laboratorio | 🟦 Requisito del host |
| **Navegador Chrome / Chromium** | Acceso a Horizon (y requisito técnico del formato COA) | 🟦 Requisito del host |
| **Editor Markdown** | Edición de documentación y registro de evidencias | 🟦 Requisito del host |

> La instalación o habilitación de componentes en el host de laboratorio requiere confirmación
> explícita antes de modificar el sistema.

---

## 8. Registro de versiones

Al ejecutar cualquier componente del laboratorio, registra la versión real en esta tabla y enlaza
su evidencia en `evidencias/`:

| Fecha | Componente | Versión declarada | Versión real | Nodo | Evidencia |
|---|---|---|---|---|---|
| 2026-12-23 | Sistema operativo (VM Perfil A) | Ubuntu 22.04 LTS o 24.04 LTS | `Ubuntu 24.04.5 LTS (noble)` (imagen cloud) | `lab-aio` | [`2026-12-23_m2-2-paso1_so-red-discos_lab-aio.md`](../evidencias/m2/2026-12-23_m2-2-paso1_so-red-discos_lab-aio.md) |
| 2026-12-23 | `chrony` | NTP en invitado Linux | `4.5-1ubuntu4.2` | `lab-aio` | [`2026-12-23_m2-2-paso2_hostname-hosts-ntp_lab-aio.md`](../evidencias/m2/2026-12-23_m2-2-paso2_hostname-hosts-ntp_lab-aio.md) |
| 2026-12-23 | Python (`venv-kolla`) | `>= 3.8` (3.12 en Ubuntu 24.04) | `3.12.3` | `lab-aio` | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../evidencias/m2/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md) |
| 2026-12-23 | `ansible-core` | `>=2.16,<2.16.99` | `2.16.20` | `lab-aio` | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../evidencias/m2/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md) |
| 2026-12-23 | `kolla-ansible` | Serie `18.x` (`unmaintained/2024.1`) | `18.8.1` (`18.8.1.dev21`, commit `a8be33be`, `openstack.kolla:1.0.0`) | `lab-aio` | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../evidencias/m2/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md) |
| 2026-12-23 | `python-openstackclient` | `6.6.0` / `6.6.1` | `6.6.1` | `lab-aio` | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../evidencias/m2/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md) |

---

## 9. Pendientes y suposiciones

Datos que **no han podido verificarse** todavía o que dependen de ejecución real en el laboratorio.
No se rellenan huecos con suposiciones.

**Categorías de clasificación:**

- **`(a)`** Bloquea el cierre de E0 o E1 *(ninguno activo)*.
- **`(b)`** Debe resolverse antes de empezar E2a *(ninguno activo)*.
- **`(c)`** Solo puede resolverse ejecutando E2a o posterior.
- **`Seguimiento externo informativo`**: depende de un tercero externo y no bloquea E0, E1 ni E2a.

| # | Dato | Clasificación | Estado | Cómo resolverlo |
|---|---|---|---|---|
| 1 | Confirmación textual de la versión evaluada por el examen COA | Seguimiento externo informativo | ⚠️ **Inferida** — Consulta enviada a OpenInfra (fecha: **2026-12-20**), sin respuesta a la fecha de este documento. La release se mantiene como inferida (Caracal 2024.1), con la evidencia indirecta registrada en §4 | Registrar la respuesta oficial cuando OpenInfra conteste a `cert@openstack.org` |
| 2 | Comprobación reproducible de registros (`quay.io/openstack.kolla` y `docker.io/kolla`) y descarga efectiva de imágenes `2024.1-ubuntu-jammy` (`kolla-ansible pull`) | (c) | ⚠️ Pendiente de evidencia en la VM | Archivar `<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`, decidir `docker_registry`/`docker_namespace` y ejecutar `kolla-ansible pull` registrando *digests* reales (respaldo: `kolla-build` local) |
| 3 | Validación de `bootstrap-servers`, `prechecks` y despliegue de `kolla-ansible` (`18.8.1`) desde `venv-kolla` en Ubuntu 24.04 LTS | (c) | 🟨 `venv` e `install-deps` ejecutados (`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`); ⚠️ `bootstrap-servers`/`prechecks` pendientes | Superar Paso 7.5 (`dbus`/`docker`), ejecutar `bootstrap-servers` y `prechecks` con `EXTRA_OPTS="--ask-become-pass"` |
| 4 | Comportamiento real de KVM anidado sobre Hyper-V (host Intel o AMD) | (c) | 🟨 Kernel y `/dev/kvm` verificados en host de laboratorio (Intel) (`2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`); ⚠️ arranque QEMU con `-accel kvm` pendiente | Ejecutar la Parte 2 de Lab M2-1-01 y archivar `<AAAA-MM-DD>_m2-1-01_arranque-qemu-kvm_lab-aio.md` demostrando `info kvm` → `kvm support: enabled` |
| 5 | Presupuestos recomendados de RAM, vCPU y disco de los perfiles A, B y C (incluyendo Cinder + Swift con 3 discos y 3 réplicas) | (c) | ⚠️ Estimación a validar | Medir el consumo real de contenedores e instancias en E2a/E2b/E3 |
| 6 | Nombre exacto del contenedor `nova_libvirt` y de los contenedores de Swift tras el despliegue | (c) | ⚠️ Pendiente de ejecución | Verificar con `docker ps` en E2a/E3a |
| 7 | Compatibilidad del complemento `osc-placement` en Caracal 2024.1 | (c) | ⚠️ Pendiente de ejecución | Instalar en el `venv` con `upper-constraints` y probar `openstack resource provider list` |
| 8 | Comportamiento en ejecución de `enable_haproxy: "yes"` y `enable_keepalived: "yes"` (valores por defecto de la [guía rápida](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html) y la [guía de HAProxy](https://docs.openstack.org/kolla-ansible/2024.1/reference/high-availability/haproxy-guide.html) 2024.1) con VIP libre `172.16.10.250` en Perfil A | (c) | ⚠️ Pendiente de ejecución | Validar en `kolla-ansible prechecks` y `deploy` en E2a (alternativa oficial: desactivar ambos con `"no"` usando la IP de NIC1 como VIP) |
| 9 | Comportamiento real de puntos de control (*checkpoints*) con la VM apagada y virtualización anidada habilitada | (c) | ⚠️ Limitación documentada por Microsoft en estado en ejecución; pendiente de validar apagada | Probar creación y restauración de checkpoint con la VM apagada en E2a y documentar en `evidencias/m2/` |

> **Pendientes cerrados antes del cierre de E0/E1:**
> - **Candidate Handbook (PDF):** renombrado en local con prefijo `local-` para excluirlo de Git; en el repositorio se conservan únicamente la URL oficial, la fecha de consulta (`2026-12-22`) y el SHA-256.
> - **Discos y réplicas de Swift:** decisión adoptada de **3 discos dedicados y 3 réplicas (`replicas = 3`)**, con `-SwiftDiskCount 3` por defecto y el tamaño como parámetro configurable.

*Actualiza esta tabla al resolver cada pendiente y elimina la fila cuando exista evidencia verificada.*
