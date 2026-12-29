# Requisitos y versiones

Matriz central de requisitos y versiones del laboratorio. **Toda versión debe quedar registrada**
para que el entorno sea reproducible y para explicar cualquier diferencia frente al examen oficial.
El resto de documentos del repositorio enlaza a la tabla
[Versión ↔ requisitos](#2-versión--requisitos-gazpacho-20261) en lugar de repetir cifras.

> 🟦 **Estado: propuesto.** Los valores de esta matriz corresponden a decisiones de diseño para
> **OpenStack 2026.1 Gazpacho (SLURP)** contrastadas con documentación oficial en las fechas
> indicadas. No existe todavía ningún despliegue de 2026.1; las comprobaciones dependientes de
> ejecución se actualizarán aquí con la salida real archivada en `evidencias/2026.1/`. Consulta las
> fuentes con URL y fecha en [Referencias oficiales](referencias/referencias-oficiales.md).

> **Instalación nueva (sin actualización desde Caracal).** El intento anterior con OpenStack 2024.1
> Caracal quedó archivado como histórico al no existir imágenes públicas descargables (consulta
> [Estado histórico de Caracal 2024.1](historico/CARACAL-2024.1-ESTADO.md)). No hay nube Caracal
> desplegada que actualizar: **OpenStack 2026.1 Gazpacho se despliega como una instalación nueva**.
> El salto SLURP soportado es `2025.1 Epoxy → 2026.1`, saltando `2025.2`; un salto directo
> `2024.1 → 2026.1` no está soportado ni probado.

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
    del soporte del fabricante y debes verificar siempre que `/dev/kvm` existe dentro de la VM,
    superar la prueba de arranque QEMU con `-accel kvm` y comprobar que Nova utiliza
    `virt_type=kvm` (laboratorio M2-1-01 en
    [M2-1 · Host Hyper-V](02-laboratorio/m2-1-host-hyperv.md)).
- **Red por nodo:** al menos **dos interfaces de red** (físicas o virtuales) por cada nodo de
  OpenStack:
  - **NIC1 (gestión/API/túnel/almacenamiento):** conectividad hacia la red de gestión y acceso a
    Internet para descargar paquetes e imágenes.
  - **NIC2 (externa/proveedor):** interfaz activa **sin dirección IP**, dedicada al puente externo
    de Neutron (`br-ex`) sobre una red aislada.
- **Almacenamiento para Cinder (bloques) y estado de Swift (objetos):**
  - **Cinder (bloques):** disco secundario o partición dedicada con espacio suficiente para crear un
    **grupo de volúmenes LVM** llamado `cinder-volumes` antes del despliegue.
  - **Swift (objetos — fuera de Kolla-Ansible 2026.1):** **Kolla-Ansible retiró el soporte para
    desplegar Swift en la serie 2025.1** (ver [notas de versión 2025.1](https://docs.openstack.org/releasenotes/kolla-ansible/2025.1.html),
    consultadas el 2026-12-26). Por ello los perfiles de despliegue de Kolla-Ansible 2026.1 **no
    requieren discos dedicados XFS para Swift**. OpenStack Swift sigue siendo un proyecto activo en
    2026.1 (`2.37.x`) y representa el **5 %** del examen COA; su estudio se cubre en
    [M10 · Object Storage (Swift)](coa/m10-object-storage-swift.md) de forma teórica y con rutas
    prácticas opcionales independientes de Kolla-Ansible (ver nota al pie de los perfiles).
- **Regla general de dimensionamiento:** deja siempre memoria RAM, hilos de CPU y espacio en disco
  libres en el host para el sistema operativo, la caché de página y la estabilidad general. Nunca
  asignes el 100 % de los recursos del host a las máquinas virtuales ni a los servicios, ni ejecutes
  el laboratorio a la vez que otras cargas pesadas.

### Perfiles de laboratorio

Los mínimos parten de la [guía rápida de Kolla-Ansible 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html)
(2 interfaces de red, 8 GB de RAM y 40 GB de disco libre por nodo, consultada el 2026-12-26). Los
valores recomendados y el reparto por rol son **estimaciones a validar** durante la ejecución real
en E2/E3:

| Perfil | Topología | Rol / Nodo | Mínimo (guía rápida 2026.1) | Recomendado (estimación a validar) | Almacenamiento |
|---|---|---|---|---|---|
| **A · Todo en uno (*all-in-one*)** | 1 VM en el host de laboratorio | Control + cómputo + red + Cinder | 8 GB RAM, 40 GB disco, 2 NIC | 16–20 GB RAM, 6–8 vCPU | Disco de SO (≥ 80–100 GB) + disco dedicado para Cinder LVM `cinder-volumes` (≥ 40–60 GB) |
| **B · Multinodo virtual** | 3 VMs (+ 1 VM de cómputo opcional) | Controlador + red | 8 GB RAM, 40 GB disco, 2 NIC | 12–16 GB RAM, 4–6 vCPU | ≥ 60–100 GB |
| **B · Multinodo virtual** | 3 VMs (+ 1 VM de cómputo opcional) | Cómputo 1 (y cómputo 2 opcional) | 8 GB RAM, 40 GB disco, 2 NIC | 8–12 GB RAM, 4–6 vCPU | ≥ 60–100 GB (SO e instancias) |
| **B · Multinodo virtual** | 3 VMs (+ 1 VM de cómputo opcional) | Almacenamiento (Cinder LVM) | 8 GB RAM, 40 GB disco, 2 NIC | 6–8 GB RAM, 2–4 vCPU | ≥ 40–60 GB SO + disco dedicado para Cinder LVM `cinder-volumes` |
| **C · Nodos físicos** | 3 nodos físicos mínimos (+ 4.º nodo opcional como segundo cómputo) | Controlador / Cómputo / Almacenamiento | 8 GB RAM, 40 GB disco, 2 NIC por nodo | ≥ 16–32 GB RAM por nodo (dejando margen libre para el host), CPU multinúcleo con VT-x/AMD-V | En el nodo de almacenamiento: disco de SO + disco/partición dedicado para Cinder LVM `cinder-volumes` |

### Alcance de Swift (5 % del COA) en OpenStack 2026.1

Dado que Kolla-Ansible eliminó el rol de despliegue de Swift en `2025.1` (y `quay.io/openstack.kolla`
no publica imágenes `2026.1` de `swift-*`, verificado el 2026-12-26), el núcleo desplegado con
Kolla-Ansible 2026.1 en los perfiles A, B y C incluye **Keystone, Nova/Placement, Neutron (ML2/OVS),
Glance, Cinder (LVM) y Horizon** (95 % del peso del COA). Para el **5 %** correspondiente a Object
Storage (Swift):

- **Alcance obligatorio del curso:** cobertura teórica completa de arquitectura, anillos, réplicas,
  contenedores, objetos, ACL y sintaxis CLI contrastada contra la
  [documentación oficial de Swift 2026.1](https://docs.openstack.org/swift/2026.1/) en
  [M10 · Object Storage (Swift)](coa/m10-object-storage-swift.md).
- **Rutas prácticas opcionales (fuera del núcleo Kolla-Ansible 2026.1):** si más adelante deseas
  practicar comandos reales de `openstack object` / `openstack container` contra un *endpoint* de
  objetos en E6, existen dos vías documentadas en M10: (1) una VM auxiliar efímera con **Swift
  All-In-One (SAIO)** o **DevStack `2026.1`** con el servicio `swift` habilitado, o (2) un clúster
  **Ceph externo con RGW** (API compatible con Swift/S3) integrado mediante la guía de Ceph externo
  de Kolla-Ansible. El script `scripts/hyperv/02-crear-vms-lab.ps1` mantiene `-SwiftDiskCount` como
  parámetro opcional con valor por defecto `0`.

> **Nota sobre un cuarto nodo físico o VM adicional:** un único nodo adicional no proporciona alta
> disponibilidad del plano de control (MariaDB/Galera y RabbitMQ requieren quórum de tres nodos de
> control). Úsalo como **segundo nodo de cómputo** para practicar agregados de hosts (*host
> aggregates*), zonas de disponibilidad (*availability zones*), migración y evacuación.

---

## 2. Versión ↔ requisitos (Gazpacho 2026.1)

Tabla única de referencia para todo el repositorio (verificada el **2026-12-26** contra
documentación oficial, repositorios `stable/2026.1` y la API pública de Quay.io, salvo donde se
indica «⚠️ No verificado»):

| Componente | Valor para Gazpacho (2026.1) | Fuente | Estado |
|---|---|---|---|
| **Release OpenStack** | **2026.1 Gazpacho** — lanzamiento **SLURP** publicado el **2026-04-01**, en estado ***Maintained*** (transición a *Unmaintained* prevista el **2027-10-27**) | [releases.openstack.org/gazpacho](https://releases.openstack.org/gazpacho/) y `series_status.yaml` | 📘 Contrastado (2026-12-26); 🟦 instalación nueva pendiente de ejecución |
| **Rama de Kolla-Ansible** | **`stable/2026.1`** (`git+https://opendev.org/openstack/kolla-ansible@stable/2026.1`) | [Kolla-Ansible 2026.1 quickstart](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html) | 📘 Contrastado (2026-12-26); 🟦 instalación pendiente de ejecución |
| **Versión de Kolla-Ansible y colección** | `kolla-ansible` serie **`22.x`** (`22.0.0`–`22.2.0`), `kolla` **`22.x`**, `ansible-collection-kolla` **`9.x`** (`9.0.0`–`9.2.0`) | [releases.openstack.org/gazpacho](https://releases.openstack.org/gazpacho/) y `deliverables/gazpacho/kolla-ansible.yaml` | 📘 Contrastado (2026-12-26) |
| **`ansible-core`** | **`ansible-core>=2.19,!=2.19.0,<2.21`** (`requirements.txt`; documentación oficial: `'ansible-core>=2.19,<2.20.99'`, Ansible **12–13**), siempre en `venv` | [Notas de versión Kolla-Ansible 2026.1](https://docs.openstack.org/releasenotes/kolla-ansible/2026.1.html), [operating-kolla 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/operating-kolla.html) y `requirements.txt` | 📘 Contrastado (2026-12-26) |
| **Python del controlador** | **`>= 3.11`** (`setup.cfg`); versión por defecto en Ubuntu 24.04 LTS: **Python 3.12** | `setup.cfg` (`stable/2026.1`) y [quickstart 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html) | 📘 Contrastado (2026-12-26) |
| **SO del host** | **Ubuntu 24.04 LTS (Noble)** (correspondencia 1:1 con imágenes `2026.1-ubuntu-noble`). Otros hosts soportados: Debian 13 (Trixie), Rocky Linux 10 y CentOS Stream 10. **Ubuntu 22.04 (Jammy) fue retirado en 2025.1** | [Kolla-Ansible 2026.1 support matrix](https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html) | 📘 Contrastado (2026-12-26) |
| **Hipervisor y libvirt** | KVM / QEMU + libvirt (`nova_libvirt` en contenedor con `virtlogd` integrado en 2026.1; `libvirt-daemon` **10.0.0** en Ubuntu 24.04) | [Kolla-Ansible 2026.1 Nova](https://docs.openstack.org/kolla-ansible/2026.1/reference/compute/nova-guide.html) y [packages.ubuntu.com](https://packages.ubuntu.com/) | 📘 Contrastado (2026-12-26); 🟦 verificación local pendiente |
| **Registro e imágenes de contenedor** | **`quay.io/openstack.kolla`** (valores por defecto de Kolla-Ansible 2026.1) con etiqueta **`2026.1-ubuntu-noble`**. Verificadas 29 imágenes núcleo disponibles vía API de Quay.io el 2026-12-26 (`docker.io/kolla` no tiene etiquetas `2026.1`). `prechecks` exige **`--use-test-images`** al usar `quay.io/openstack.kolla` | `ansible/group_vars/all/common.yml`, `ansible/roles/prechecks/tasks/registry_checks.yml` (`stable/2026.1`) y API de Quay.io | 📘 Contrastado (2026-12-26); 🟦 `pull` pendiente de ejecución en E2a |
| **Motor de contenedores** | **Docker** por defecto (`kolla_container_engine: "docker"`); **Podman** soportado (`kolla_container_engine: "podman"`, migrable con `kolla-ansible migrate-container-engine`) | `ansible/group_vars/all/common.yml`, [bootstrap-servers 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/reference/deployment-and-bootstrapping/bootstrap-servers.html) | 📘 Contrastado (2026-12-26) |
| **Base de datos y balanceo** | **MariaDB + ProxySQL** activados por defecto (`enable_mariadb: true`, `enable_proxysql: "{{ enable_mariadb }}"`); **HAProxy + Keepalived** activos por defecto para APIs/Horizon (`enable_haproxy: true`, `enable_keepalived: true`) | `ansible/group_vars/all/mariadb.yml`, `proxysql.yml`, `haproxy.yml` (`stable/2026.1`) | 📘 Contrastado (2026-12-26) |
| **Mecanismo de red (ML2)** | **Open vSwitch (`openvswitch`)** por defecto y explícito en `globals.yml` (`neutron_plugin_agent: "openvswitch"`); **`ovn`** como alternativa moderna. **`linuxbridge` fue eliminado en 2026.1** | [Kolla-Ansible 2026.1 Neutron](https://docs.openstack.org/kolla-ansible/2026.1/reference/networking/neutron.html) y [notas de versión 2026.1](https://docs.openstack.org/releasenotes/kolla-ansible/2026.1.html) | 📘 Contrastado (2026-12-26) |
| **Almacenamiento (Cinder / Swift)** | **Cinder** con *backend* LVM (`enable_cinder: true`, `enable_cinder_backend_lvm: true`, `enable_cinder_backup: false` sin Ceph/NFS/S3, VG `cinder-volumes`). **Swift retirado de Kolla-Ansible en 2025.1** | [Kolla-Ansible 2026.1 Cinder](https://docs.openstack.org/kolla-ansible/2026.1/reference/storage/cinder-guide.html), `ansible/group_vars/all/cinder.yml` y [notas de versión 2025.1](https://docs.openstack.org/releasenotes/kolla-ansible/2025.1.html) | 📘 Contrastado (2026-12-26) |
| **Cliente OpenStack** | `python-openstackclient` **`9.0.1`** (`openstacksdk` `4.10.0`, `osc-lib` `4.4.0`), instalado en `venv` con `-c https://releases.openstack.org/constraints/upper/2026.1` | `upper-constraints.txt` (`stable/2026.1`) y [quickstart 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html) | 📘 Contrastado (2026-12-26) |
| **Mínimos de la guía rápida** | **2 NIC**, **8 GB de RAM**, **40 GB de disco libre** por nodo | [Kolla-Ansible 2026.1 quickstart](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html) | 📘 Contrastado (2026-12-26) |
| **Navegador (examen COA)** | Chrome o Chromium actualizado | [openstack.org/coa](https://www.openstack.org/coa/) | 📘 Contrastado (2026-12-17) |

---

## 3. Implicaciones técnicas de desplegar 2026.1 Gazpacho

Cada punto recoge su fuente y fecha de consulta o el aviso «⚠️ No verificado».

### 3.1 Ciclo SLURP *Maintained* e higiene de seguridad del laboratorio

OpenStack **2026.1 Gazpacho** es un lanzamiento **SLURP** (*Skip Level Upgrade Release Process*)
publicado el **2026-04-01** que se encuentra en estado ***Maintained*** hasta el **2027-10-27**
(fuente: [releases.openstack.org/gazpacho/](https://releases.openstack.org/gazpacho/) y
`series_status.yaml`, consultados el 2026-12-26). A diferencia de Caracal 2024.1 (*Unmaintained*),
Gazpacho recibe correcciones oficiales y dispone de imágenes actualizadas para Ubuntu 24.04 LTS.

Aun tratándose de una versión mantenida, **las imágenes públicas de `quay.io/openstack.kolla` están
orientadas a evaluación y laboratorio**, no a producción sin construcción ni registro propio. Por
ello se mantienen estas reglas de higiene obligatorias:

1. Mantener el entorno completamente aislado y **nunca exponer Horizon ni las API a Internet**.
2. Restringir el acceso desde la red local únicamente al host de laboratorio y usar SSH solo con
   clave pública.
3. Usar contraseñas generadas exclusivamente para el laboratorio (`kolla-genpwd`, archivo
   `/etc/kolla/passwords.yml` con permisos `600` y fuera del repositorio), sin reutilizarlas en
   ninguna cuenta personal o profesional.
4. No alojar datos personales, confidenciales ni servicios reales dentro de la nube de prácticas.

### 3.2 Sistema operativo del host y correspondencia 1:1 de imágenes

En la [matriz de soporte de Kolla-Ansible 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html)
(consultada el 2026-12-26) los sistemas operativos de host soportados son **Ubuntu 24.04 LTS
(Noble)**, **Debian 13 (Trixie)**, **Rocky Linux 10** y **CentOS Stream 10**. **Ubuntu 22.04 LTS
(Jammy) fue eliminado en 2025.1** y ya no está soportado.

- **Correspondencia exacta 1:1 en el laboratorio:** el host ejecuta **Ubuntu 24.04 LTS (Noble)**
  (Python 3.12, `libvirt-daemon` `10.0.0`) y, al fijar `kolla_base_distro: "ubuntu"`, Kolla-Ansible
  2026.1 calcula automáticamente la etiqueta **`2026.1-ubuntu-noble`** mediante el mapa interno
  `kolla_base_distro_version_default_map` (`ansible/group_vars/all/common.yml`).
- La variable antigua `distro_python_version` fue **eliminada** en 2026.1: no debe declararse en
  `globals.yml`.

### 3.3 Kolla-Ansible 22.x, nueva CLI en Python, Ansible 12–13 y `venv`

- **Rama y paquete:** la serie de `kolla-ansible` para `2026.1` es **`22.x`** (`22.0.0` a `22.2.0`),
  instalada desde **`stable/2026.1`** (`pip install git+https://opendev.org/openstack/kolla-ansible@stable/2026.1`).
- **Dependencias de compilación en Ubuntu 24.04:** la [guía rápida 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html)
  añade explícitamente **`libdbus-glib-1-dev`** junto a `git python3-dev libffi-dev gcc libssl-dev
  python3-venv`.
- **Rango de Ansible:** `requirements.txt` de `stable/2026.1` fija
  **`ansible-core>=2.19,!=2.19.0,<2.21`** (documentado como `'ansible-core>=2.19,<2.20.99'`,
  Ansible **12–13**). Requiere **Python `>= 3.11`** (Ubuntu 24.04 trae Python 3.12).
- **Entorno virtual obligatorio:** instala siempre `kolla-ansible`, `ansible-core` y
  `python-openstackclient` dentro de un entorno virtual (`python3 -m venv`), nunca a nivel de
  sistema (PEP 668 en Ubuntu 24.04). Consulta la
  [guía de entornos virtuales de Kolla-Ansible 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/virtual-environments.html).
- **Reescritura de la CLI de `kolla-ansible` en Python (`cliff`):**
  - El antiguo script Bash `tools/kolla-ansible` fue reemplazado por el punto de entrada Python
    `kolla_ansible.cmd.kolla_ansible:main` (`setup.cfg`, `kolla_ansible/ansible.py`, consultados el
    2026-12-26).
  - La sintaxis oficial coloca el **subcomando antes de `-i`**:
    `kolla-ansible <subcomando> -i ~/all-in-one` (por ejemplo `kolla-ansible bootstrap-servers -i
    ~/all-in-one`). Los subcomandos de MariaDB usan guion medio (`mariadb-recovery`,
    `mariadb-backup`) y existe el subcomando `check` y `migrate-container-engine`.
  - **Elevación `sudo` interactiva:** la nueva CLI Python **no** acepta `-K` / `--ask-become-pass`
    ni lee la antigua variable `EXTRA_OPTS` del script Bash. Como `kolla_ansible/utils.py` ejecuta
    `ansible-playbook` heredando el entorno y la terminal, en `ansible-core` 2.19/2.20 la petición
    interactiva de contraseña `sudo` se activa mediante la variable oficial de entorno
    **`ANSIBLE_BECOME_ASK_PASS=true`** (o `become_ask_pass = True` bajo `[privilege_escalation]` en
    `ansible.cfg`), sin pasar contraseñas en texto plano en la línea de comandos.

### 3.4 Imágenes de contenedor y salvaguarda `--use-test-images`

- **Registro por defecto:** `ansible/group_vars/all/common.yml` (`stable/2026.1`) define por
  defecto **`docker_registry: "quay.io"`** y **`docker_namespace: "openstack.kolla"`**. No es
  necesario sobrescribirlos en `globals.yml` salvo que uses un registro privado propio.
- **Disponibilidad contrastada (2026-12-26):** consulta directa a la API pública de
  `quay.io/openstack.kolla` confirmó etiquetas **`2026.1-ubuntu-noble`** activas para las **29
  imágenes núcleo** necesarias en el laboratorio (`fluentd`, `kolla-toolbox`, `cron`, `haproxy`,
  `keepalived`, `proxysql`, `mariadb-server`, `rabbitmq`, `memcached`, `keystone`,
  `placement-api`, `glance-api`, `nova-*`, `neutron-*`, `ovn-*`, `cinder-*`, `horizon`). En
  `docker.io/kolla` no existen etiquetas `2026.1`, y en `quay.io/openstack.kolla` no existen
  etiquetas `2026.1` de `swift-*`.
- **Salvaguarda obligatoria en `prechecks`:** `ansible/roles/prechecks/tasks/registry_checks.yml`
  (`stable/2026.1`) detiene `kolla-ansible prechecks` cuando detecta `quay.io/openstack.kolla` con
  el aviso de que son imágenes pensadas para pruebas. En el laboratorio debe pasarse el argumento
  oficial **`--use-test-images`**:
  `ANSIBLE_BECOME_ASK_PASS=true kolla-ansible prechecks -i ~/all-in-one --use-test-images`.
- En el Paso 6 de [M2-2](02-laboratorio/m2-2-aio-hyperv.md) se archiva la comprobación reproducible
  de `quay.io/openstack.kolla` desde la VM y tras `kolla-ansible pull` se registran los *digests*
  reales en `evidencias/2026.1/`.

### 3.5 Motor de contenedores y arranque de Docker en `bootstrap-servers`

- El motor por defecto de Kolla-Ansible 2026.1 es **Docker** (`kolla_container_engine: "docker"`),
  con **Podman** soportado (`kolla_container_engine: "podman"`) y migración mediante
  `kolla-ansible migrate-container-engine`. El laboratorio mantiene **Docker**.
- Según la colección `ansible-collection-kolla` (`stable/2026.1`, rol `docker`, consultado el
  2026-12-26), `kolla-ansible bootstrap-servers` en Ubuntu 24.04:
  1. Configura el repositorio oficial `https://download.docker.com/linux/ubuntu` en formato deb822
     (`/etc/apt/sources.list.d/docker.sources` firmado con `/etc/apt/keyrings/docker.asc`).
  2. Instala `docker-ce` y `apparmor` (enmascarando brevemente `docker.service` antes de configurar
     para no crear reglas `iptables` prematuras).
  3. Escribe `/etc/docker/daemon.json` con `"iptables": false`, `"bridge": "none"` e
     `"ip-forward": false` (por eso las pruebas de contenedor mínimo en el Paso 7.5 deben usar
     `--network none` o `--network host`).
  4. Detecta automáticamente si Docker utiliza el *snapshotter* de `containerd` (`overlayfs` /
     `io.containerd.snapshotter.v1`, presente en Docker 29+) y configura `/etc/containerd/config.toml`
     en consecuencia.

### 3.6 Cambios de arquitectura en 2026.1 (ProxySQL, uWSGI, Neutron y Cinder)

- **MariaDB + ProxySQL:** desde `2025.2`, **ProxySQL** se habilita automáticamente siempre que
  MariaDB está activo (`enable_proxysql: "{{ enable_mariadb }}"`, `mariadb_loadbalancer: proxysql`).
  Se eliminó el antiguo balanceo de base de datos en HAProxy y el contenedor `mariadb_clustercheck`.
- **Servicios API unificados bajo uWSGI:** en `2026.1` todos los servicios API de OpenStack corren
  bajo **uWSGI** (se eliminó Apache WSGI). El antiguo rol `common` se reestructuró en
  `kolla_toolbox` (grupo `[kolla_toolbox]`), `cron`, `kolla_logs` y `fluentd`.
- **Mecanismo de red (ML2/OVS):** el valor por defecto sigue siendo **Open vSwitch**
  (`neutron_plugin_agent: "openvswitch"`), con **`ovn`** como alternativa moderna. El controlador
  **`linuxbridge` fue eliminado** en `2026.1` tanto de Neutron como de Kolla-Ansible. Los
  contenedores envoltorio de agentes Neutron (`neutron_agents_wrappers: true`) vienen activados por
  defecto. Esta elección coincide con la implementación de referencia habitual de preparación COA
  (OVS, LVM, KVM/QEMU).
- **Cinder LVM y `enable_cinder_backup`:** en `2026.1`, `enable_cinder_backup` es **`true`** por
  defecto con `cinder_backup_driver: "ceph"`. En un laboratorio con **Cinder LVM sin Ceph**, debes
  declarar **`enable_cinder_backup: false`** en `globals.yml` (o configurar un *backend* NFS o S3
  cuando practiques copias de seguridad en M9). En inventarios multinodo de `2026.1`, el grupo
  `[cinder-volume]` por defecto apunta a `cinder` (`control`), mientras que el grupo específico
  **`[cinder-volume-lvm]`** (y `[tgtd]`) apunta a **`storage`**.
- **Servicios núcleo por defecto (`enable_openstack_core: true`):** habilita `keystone`,
  `placement`, `glance`, `nova`, `neutron`, `heat` y `horizon`. Como Heat no forma parte del examen
  COA, en `globals.yml` del laboratorio puede desactivarse con `enable_heat: false` para ahorrar
  memoria RAM en el Perfil A.

### 3.7 Cliente de línea de comandos (`python-openstackclient`) y credenciales

- La versión de `python-openstackclient` fijada en `upper-constraints.txt` de **`stable/2026.1`**
  es **`9.0.1`** (`openstacksdk` `4.10.0`, `osc-lib` `4.4.0`; consultado el 2026-12-26).
- Instálalo dentro del entorno virtual con las restricciones oficiales:
  `pip install python-openstackclient -c https://releases.openstack.org/constraints/upper/2026.1`
  (verificado `200 OK` el 2026-12-26).
- `kolla-ansible post-deploy` genera tanto **`/etc/kolla/clouds.yaml`** (método principal en la
  guía rápida 2026.1, copiable a `~/.config/openstack/clouds.yaml` o referenciable con
  `OS_CLIENT_CONFIG_FILE`) como **`/etc/kolla/admin-openrc.sh`** (junto con `admin-openrc-system.sh`,
  `public-openrc.sh` y `public-openrc-system.sh`; verificado en `ansible/post-deploy.yml` de
  `stable/2026.1`).

### 3.8 Keystone y políticas RBAC en 2026.1 Gazpacho

- Keystone define los roles por defecto **`admin`**, **`member`** y **`reader`** (además de
  `manager` y `service` dentro de *Consistent and Secure Default RBAC*) junto con los alcances
  (*scopes*) de **sistema**, **dominio** y **proyecto** (fuente:
  [Keystone 2026.1](https://docs.openstack.org/keystone/2026.1/admin/tokens-overview.html),
  consultada el 2026-12-26).
- **Cambio importante respecto a 2024.1** en `[oslo_policy] enforce_new_defaults` y `enforce_scope`
  en **OpenStack 2026.1 Gazpacho** (verificado el 2026-12-26 en `docs.openstack.org/<servicio>/2026.1/`
  y en `cinder/policy.py` de `stable/2026.1`, sobre `oslo.policy 5.0.0`):
  - **Keystone, Nova, Neutron y Glance:** aplican **`enforce_new_defaults = True`** y
    **`enforce_scope = True`** **por defecto**. Las reglas antiguas deprecadas ya no se evalúan
    como respaldo por omisión.
  - **Cinder:** todavía sobrescribe ambos parámetros a **`enforce_new_defaults = False`** y
    **`enforce_scope = False`** en `cinder/policy.py` (`stable/2026.1`) hasta completar su
    transición RBAC.
  - **Swift:** utiliza su propio modelo de ACL y *middleware* de autenticación con Keystone en lugar
    de `oslo.policy`.

---

## 4. Relación entre la versión del laboratorio (2026.1) y el examen COA

No existe una declaración textual oficial en la página de OpenInfra ni en el *Candidate Handbook*
v3.0 (vigente desde 2025-08-14) que indique explícitamente qué versión de OpenStack evalúa el
examen COA. Las pistas indirectas recogidas siguen apuntando a Caracal 2024.1 como versión
**inferida** del examen:

| Pista | Qué indica | Fuerza de la evidencia |
|---|---|---|
| Página oficial del COA ([openstack.org/coa](https://www.openstack.org/coa/)) | Bajo «OpenStack release being tested» muestra una imagen identificativa de Caracal 2024.1 (observación del autor el 2026-12-17) | Media: elemento gráfico sin texto explícito |
| Mirantis OS220 y OS250 ([training.mirantis.com](https://training.mirantis.com/)) | El título de ambos cursos incluye «(Caracal)» y sus páginas indican que preparan para el examen COA (consultadas el 2026-12-17 y el 2026-12-22) | Media: proveedor externo de formación, no la especificación del examen |
| Mirantis OS100 ([training.mirantis.com](https://training.mirantis.com/)) | El texto de la página no especifica versión | No aporta |
| Consulta enviada a `cert@openstack.org` | Correo enviado el **2026-12-20** solicitando confirmación de la versión vigente, **sin respuesta a la fecha de este documento** | Pendiente de respuesta oficial |

**Decisión del curso:** tras quedar bloqueado el despliegue de 2024.1 Caracal por falta de imágenes
preconstruidas públicas (ver [CARACAL-2024.1-ESTADO.md](historico/CARACAL-2024.1-ESTADO.md)), el
**laboratorio del curso se migra mediante instalación nueva a OpenStack 2026.1 Gazpacho** (SLURP,
*Maintained*), para garantizar un entorno reproducible y sin compilación manual de imágenes. Las
competencias evaluadas en el COA (CLI `openstack`, Horizon, Keystone, Nova, Neutron con OVS, Cinder
con LVM y Glance) son directamente transferibles entre ambas ramas, anotando explícitamente las
diferencias verificadas.

| Aspecto | Valor | Estado |
|---|---|---|
| Versión activa del laboratorio | **2026.1 Gazpacho** (SLURP, publicada el 2026-04-01; estado *Maintained*; **instalación nueva**) | 🟦 En preparación (sin despliegue) |
| Rama de despliegue | `stable/2026.1` (paquete `kolla-ansible` serie `22.x`) | 🟦 Propuesto |
| Versión evaluada en el examen COA | **2024.1 Caracal (inferida)** — consulta enviada a OpenInfra (2026-12-20) sin respuesta | ⚠️ **Inferida** |

### Diferencias documentadas entre la inferencia COA (2024.1) y el laboratorio (2026.1)

| Aspecto | Inferencia COA (2024.1 Caracal) | Laboratorio activo (2026.1 Gazpacho) | Impacto en el estudio |
|---|---|---|---|
| Creación y gestión con CLI (`openstack`) | `python-openstackclient 6.6.x` | `python-openstackclient 9.0.1` | Comandos centrales equivalentes (`server`, `network`, `volume`, `image`, `user`/`role`); validar detalles en E4–E6 |
| Autenticación (`admin-openrc.sh` vs `clouds.yaml`) | Ambos generados por `post-deploy` | Ambos generados por `post-deploy` (`clouds.yaml` recomendado en quickstart) | M3 y M4 cubren ambos formatos |
| Políticas RBAC (`enforce_new_defaults` / `enforce_scope`) | `True` por defecto solo en Nova; `False` en Keystone, Neutron, Cinder y Glance | **`True` por defecto en Keystone, Nova, Neutron y Glance**; `False` todavía en Cinder | M4 explica el cambio; el laboratorio 2026.1 es más estricto con roles y alcances |
| Almacenamiento de objetos (Swift, 5 % COA) | Desplegable con Kolla-Ansible 2024.1 | **Retirado de Kolla-Ansible** en 2025.1 | M10 cubre teoría 2026.1 + rutas prácticas opcionales (SAIO/DevStack o Ceph RGW) |
| Flujo de Horizon para lanzar una instancia | — | Pendiente de documentar tras E3a | ⏳ |

> **Regla de citación:** enlaza siempre la documentación de la versión activa del laboratorio
> (`https://docs.openstack.org/<servicio>/2026.1/`), **nunca** `/latest/`.

### Registro de verificación documental

| Fecha | Fuente | Dato verificado |
|---|---|---|
| 2026-07-29 | <https://www.openstack.org/coa/requirements/> | Dominios y pesos iniciales del examen COA |
| 2026-12-17 | <https://www.openstack.org/coa/> | Formato (3 h, 400 USD, sin repetición incluida, vigencia 36 meses, proctorizado en línea) e imagen de Caracal bajo «OpenStack release being tested» sin texto explícito |
| 2026-12-17 | <https://training.mirantis.com/> | Cursos Mirantis OS220 y OS250 referenciados a Caracal como preparación para el COA |
| 2026-12-22 | <https://www.openstack.org/assets/coa/The-OpenStack-Foundation-Certification-Candidate-Handbook.pdf> | Candidate Handbook v3.0 (vigente desde 2025-08-14) consultado; SHA-256 `DE0DD7BEB3899688A57AE8DEF1DD3EAB2C93C9617EDED3D834F72FF41C7A45D6` (copia local excluida de Git mediante `local-*`); no indica textualmente la versión de OpenStack evaluada |
| 2026-12-22 | <https://www.openstack.org/software/project-navigator/openstack-components/> | Catálogo activo verificado directamente; Murano, Searchlight, Senlin, Monasca y Vitrage retirados/fuera de catálogo activo |
| 2026-12-22 | <https://www.openstack.org/marketplace/training/centre-for-development-of-advanced-computing/c-dac-training-for-openstack/> | URL oficial del programa C-DAC registrada en referencias complementarias |
| 2026-12-22 | <https://www.openstack.org/coa/requirements/> | Lista oficial de tareas por dominio; Heat, Octavia y Ceilometer/Aodh no forman parte del examen COA |
| 2026-12-22 | <https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/enable-nested-virtualization> y `setup-nat-network` | Requisitos de anidación AMD/Intel, falta de soporte oficial para otros hipervisores, límite de una sola red `NetNat` por host y restricciones de checkpoints/memoria dinámica |
| 2026-12-22 | <https://packages.ubuntu.com/> | `libvirt-daemon` `10.0.0` en Ubuntu 24.04 (Noble) |
| 2026-12-22 | <https://csrc.nist.gov/pubs/sp/800/145/final> | NIST SP 800-145 (septiembre de 2011): 5 características esenciales, 3 modelos de servicio, 4 modelos de despliegue |
| 2026-12-24 | <https://www.qemu.org/docs/master/system/invocation.html>, `monitor.html` y <https://download.cirros-cloud.net/0.6.2/MD5SUMS> | QEMU `-accel kvm` en solitario falla explícitamente sin retroceder a TCG; `-nographic` multiplexa consola y monitor (`Ctrl+A c`), `info kvm` e `info accelerators` confirman aceleración; CirrOS 0.6.2 publica `MD5SUMS` (sin `SHA256SUMS`) |
| 2026-12-26 | <https://releases.openstack.org/gazpacho/>, `series_status.yaml` y `deliverables/gazpacho/kolla-ansible.yaml` | OpenStack 2026.1 Gazpacho publicada el 2026-04-01, lanzamiento SLURP en estado *Maintained* hasta 2027-10-27; `kolla-ansible` y `kolla` serie `22.x` (`22.0.0`–`22.2.0`), `ansible-collection-kolla` `9.x` (`9.0.0`–`9.2.0`); rama `stable/2026.1`; salto SLURP soportado `2025.1 → 2026.1` |
| 2026-12-26 | <https://releases.openstack.org/constraints/upper/2026.1> | Responde `200 OK` (redirige a `opendev.org/openstack/requirements/raw/branch/stable/2026.1/upper-constraints.txt`); fija `python-openstackclient===9.0.1`, `openstacksdk===4.10.0`, `osc-lib===4.4.0`, `oslo.policy===5.0.0` |
| 2026-12-26 | <https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html>, `quickstart.html`, `operating-kolla.html`, `bootstrap-servers.html` y notas de versión `2025.1`/`2025.2`/`2026.1` | Hosts soportados: Ubuntu 24.04 (Noble), Debian 13, Rocky 10, CS10 (Jammy retirado); Python `>=3.11`; `ansible-core>=2.19,!=2.19.0,<2.21` (Ansible 12–13); paquete APT `libdbus-glib-1-dev`; Swift retirado en 2025.1; Linux Bridge retirado en 2026.1; ProxySQL activo por defecto con MariaDB; uWSGI unificado; `kolla_toolbox`/`cron`/`kolla_logs`; `distro_python_version` eliminado |
| 2026-12-26 | `kolla-ansible` (`stable/2026.1`: `kolla_ansible/ansible.py`, `cli/commands.py`, `utils.py`, `ansible/group_vars/all/*`, `ansible/roles/prechecks/tasks/registry_checks.yml`, `ansible/post-deploy.yml`) y `ansible-collection-kolla` (`stable/2026.1`) | CLI reescrita en Python (`cliff`), subcomando antes de `-i`, sin `-K` ni `EXTRA_OPTS` (usar `ANSIBLE_BECOME_ASK_PASS=true` en `ansible-core 2.19+`); `prechecks` exige `--use-test-images` con `quay.io/openstack.kolla`; `enable_cinder_backup: true` (Ceph) por defecto → fijar `false` con LVM; grupo `[cinder-volume-lvm]` → `storage`; rol `docker` soporta *snapshotter* `containerd`/`overlayfs` y fija `bridge: none`/`iptables: false` |
| 2026-12-26 | API pública de <https://quay.io/organization/openstack.kolla> y Docker Hub | Verificadas 29 imágenes núcleo con etiqueta `2026.1-ubuntu-noble` disponibles en `quay.io/openstack.kolla`; `swift-*` sin etiquetas `2026.1`; `docker.io/kolla` sin etiquetas `2026.1` |
| 2026-12-26 | Documentación de servicios `2026.1` (`keystone`, `nova`, `neutron`, `glance`, `cinder` y `cinder/policy.py` en `stable/2026.1`) | `enforce_new_defaults = True` y `enforce_scope = True` por defecto en Keystone, Nova, Neutron y Glance; Cinder los sobrescribe todavía a `False` en `2026.1` |

*Actualiza esta tabla cada vez que vuelvas a verificar un dato.*

---

## 5. Dominios y pesos del examen COA

Fuente: [COA exam requirements](https://www.openstack.org/coa/requirements/) (consultada el
2026-12-22).

| Dominio | Peso | Servicio | Cobertura en laboratorio 2026.1 |
|---|---|---|---|
| Compute | **35 %** | Nova | Desplegado con Kolla-Ansible 2026.1 |
| Networking | **30 %** | Neutron | Desplegado con Kolla-Ansible 2026.1 (ML2/OVS) |
| Identity | **15 %** | Keystone | Desplegado con Kolla-Ansible 2026.1 |
| Block Storage | **10 %** | Cinder | Desplegado con Kolla-Ansible 2026.1 (LVM `cinder-volumes`) |
| Object Storage | **5 %** | Swift | Teoría 2026.1 + rutas prácticas opcionales (retirado de Kolla-Ansible en 2025.1) |
| Image Management | **5 %** | Glance | Desplegado con Kolla-Ansible 2026.1 |

**Implicación directa en la planificación del laboratorio:** Compute y Networking suman el 65 % de
la evaluación, y los cinco dominios desplegables mediante Kolla-Ansible 2026.1 cubren el **95 %**
del examen de forma práctica directa, completándose el **5 %** restante (Swift) mediante teoría
contrastada 2026.1 y laboratorio auxiliar opcional en [M10](coa/m10-object-storage-swift.md). Para
contrastar temas complementarios de formación externa frente a esta lista oficial, consulta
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

## 8. Registro de versiones (OpenStack 2026.1 Gazpacho)

Al ejecutar cualquier componente del laboratorio **2026.1** (instalación nueva), registra la
versión real en esta tabla y enlaza su evidencia en `evidencias/2026.1/`. Las versiones capturadas
en el intento histórico de Caracal 2024.1 permanecen archivadas en
[CARACAL-2024.1-ESTADO.md](historico/CARACAL-2024.1-ESTADO.md) y no se mezclan con el entorno
activo.

| Fecha | Componente | Versión declarada (2026.1) | Versión real | Nodo | Evidencia |
|---|---|---|---|---|---|
| — | Sistema operativo (VM Perfil A) | Ubuntu 24.04 LTS (Noble) | — *(pendiente de captura en 2026.1)* | `lab-aio` | ⏳ `evidencias/2026.1/` |
| — | `chrony` | NTP en invitado Linux | — | `lab-aio` | ⏳ `evidencias/2026.1/` |
| — | Python (`venv-kolla`) | `>= 3.11` (3.12 en Ubuntu 24.04) | — | `lab-aio` | ⏳ `evidencias/2026.1/` |
| — | `ansible-core` | `>=2.19,!=2.19.0,<2.21` (Ansible 12–13) | — | `lab-aio` | ⏳ `evidencias/2026.1/` |
| — | `kolla-ansible` | Serie `22.x` (`stable/2026.1`) | — | `lab-aio` | ⏳ `evidencias/2026.1/` |
| — | `ansible-collection-kolla` | Serie `9.x` | — | `lab-aio` | ⏳ `evidencias/2026.1/` |
| — | `docker-ce` | Instalado por `bootstrap-servers` | — | `lab-aio` | ⏳ `evidencias/2026.1/` |
| — | `python-openstackclient` | `9.0.1` (`upper/2026.1`) | — | `lab-aio` | ⏳ `evidencias/2026.1/` |

---

## 9. Pendientes y suposiciones

Datos que **no han podido verificarse** todavía o que dependen de ejecución real del laboratorio
**2026.1 Gazpacho**. No se rellenan huecos con suposiciones.

**Categorías de clasificación:**

- **`(a)`** Bloquea el cierre de E0 o E1 *(ninguno activo)*.
- **`(b)`** Debe resolverse antes de empezar E2a *(ninguno activo)*.
- **`(c)`** Solo puede resolverse ejecutando E2a o posterior sobre 2026.1.
- **`Seguimiento externo informativo`**: depende de un tercero externo y no bloquea E0, E1 ni E2a.

| # | Dato | Clasificación | Estado | Cómo resolverlo |
|---|---|---|---|---|
| 1 | Confirmación textual de la versión evaluada por el examen COA | Seguimiento externo informativo | ⚠️ **Inferida** — Consulta enviada a OpenInfra (fecha: **2026-12-20**), sin respuesta a la fecha de este documento. El laboratorio se ejecuta sobre 2026.1 Gazpacho (*Maintained*) | Registrar la respuesta oficial cuando OpenInfra conteste a `cert@openstack.org` |
| 2 | Descarga efectiva de imágenes `2026.1-ubuntu-noble` desde `quay.io/openstack.kolla` (`kolla-ansible pull`) y registro de *digests* | (c) | 📘 Etiquetas verificadas vía API de Quay.io (2026-12-26); ⚠️ pendiente de ejecución desde la VM | Archivar `evidencias/2026.1/<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md` y ejecutar `kolla-ansible pull` en E2a |
| 3 | Validación de `ANSIBLE_BECOME_ASK_PASS=true`, `bootstrap-servers`, `prechecks --use-test-images`, `deploy` y `post-deploy` de `kolla-ansible` (`22.x`) en Ubuntu 24.04 LTS | (c) | 🟦 Propuesto (sin ejecución en 2026.1) | Ejecutar M2-2 desde instalación limpia en `lab-aio` y archivar las evidencias en `evidencias/2026.1/` |
| 4 | Comportamiento real de KVM anidado sobre Hyper-V (host Intel o AMD) incluyendo prueba activa de arranque QEMU con `-accel kvm` | (c) | 🟦 Propuesto para 2026.1 | Ejecutar Lab M2-1-01 (Partes 1 y 2) en la nueva VM `lab-aio` y archivar `evidencias/2026.1/<AAAA-MM-DD>_m2-1-01_arranque-qemu-kvm_lab-aio.md` demostrando `info kvm` → `kvm support: enabled` |
| 5 | Presupuestos recomendados de RAM, vCPU y disco de los perfiles A, B y C en 2026.1 (incluidos ProxySQL y Cinder LVM) | (c) | ⚠️ Estimación a validar | Medir el consumo real de contenedores e instancias en E2a/E2b/E3 |
| 6 | Listado exacto de contenedores activos (`nova_libvirt`, `proxysql`, `kolla_toolbox`, `cinder_volume`, `tgtd`, `iscsid`, agentes Neutron) tras `deploy` | (c) | ⚠️ Pendiente de ejecución | Verificar con `docker ps` en E2a/E3a y archivar evidencia |
| 7 | Compatibilidad del complemento `osc-placement` con `python-openstackclient 9.0.1` en 2026.1 | (c) | ⚠️ Pendiente de ejecución | Instalar en el `venv` con `-c https://releases.openstack.org/constraints/upper/2026.1` y probar `openstack resource provider list` |
| 8 | Comportamiento en ejecución de `enable_haproxy: true` y `enable_keepalived: true` con VIP libre en `kolla_internal_vip_address` en Perfil A | (c) | ⚠️ Pendiente de ejecución | Validar en `kolla-ansible prechecks --use-test-images` y `deploy` en E2a (alternativa oficial: fijar ambos a `false` usando la IP de NIC1 como VIP) |
| 9 | Comportamiento real de puntos de control (*checkpoints*) con la VM apagada y virtualización anidada habilitada | (c) | ⚠️ Limitación documentada por Microsoft en estado en ejecución; pendiente de validar apagada | Probar creación y restauración de checkpoint con la VM apagada en E2a y documentar en `evidencias/2026.1/` |
| 10 | Ruta práctica opcional para Swift (M10, 5 % del COA) fuera de Kolla-Ansible 2026.1 | (c) | 🟦 Propuesto (decisión diferida a E6) | Decidir en E6 si basta la cobertura teórica de M10 o si se levanta una VM auxiliar con SAIO / DevStack `2026.1` o Ceph RGW externo |

> **Decisiones cerradas de alcance:**
> - **Candidate Handbook (PDF):** renombrado en local con prefijo `local-` para excluirlo de Git; en el repositorio se conservan únicamente la URL oficial, la fecha de consulta (`2026-12-22`) y el SHA-256.
> - **Transición a OpenStack 2026.1 Gazpacho:** instalación nueva tras el archivo histórico de Caracal 2024.1 ([CARACAL-2024.1-ESTADO.md](historico/CARACAL-2024.1-ESTADO.md)); sin despliegue de Swift vía Kolla-Ansible (retirado en 2025.1).

*Actualiza esta tabla al resolver cada pendiente y elimina la fila cuando exista evidencia verificada.*
