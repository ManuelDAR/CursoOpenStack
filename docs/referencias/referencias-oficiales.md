# Referencias oficiales

Todas las referencias se consultaron en la fecha indicada. Este repositorio distingue explícitamente
entre **documentación oficial** y **referencia complementaria**. Los datos que no pueden
verificarse en fuentes oficiales se registran en
[Pendientes y suposiciones](../00-requisitos-y-versiones.md#9-pendientes-y-suposiciones).

> 📘 **Estado:** contenido contrastado con documentación oficial.

---

## 1. OpenInfra Foundation y OpenStack — documentación oficial

| Recurso | URL | Dato que aporta | Fecha de consulta |
|---|---|---|---|
| Certified OpenStack Administrator (COA) | <https://www.openstack.org/coa/> | Formato práctico en inglés, 3 h, 400 USD, sin repetición incluida, 36 meses de vigencia, proctorizado en línea. Bajo «OpenStack release being tested» aparece una imagen de Caracal sin texto explícito (versión **inferida**; consulta enviada a `cert@openstack.org` el 2026-12-20 sin respuesta a la fecha) | 2026-12-17 |
| COA exam requirements | <https://www.openstack.org/coa/requirements/> | Dominios, pesos (Compute 35 %, Networking 30 %, Identity 15 %, Block Storage 10 %, Object Storage 5 %, Image Management 5 %) y lista oficial de tareas; confirma que Heat, Octavia y Ceilometer/Aodh no están en el examen | 2026-12-22 |
| Candidate Handbook (PDF, v3.0, vigente desde 2025-08-14) | <https://www.openstack.org/assets/coa/The-OpenStack-Foundation-Certification-Candidate-Handbook.pdf> | Políticas, requisitos técnicos y reglas del examen; no declara textualmente la versión de OpenStack evaluada. SHA-256 verificado: `DE0DD7BEB3899688A57AE8DEF1DD3EAB2C93C9617EDED3D834F72FF41C7A45D6` (copia local conservada fuera de Git mediante `local-*` por derechos de autor) | 2026-12-22 |
| OpenStack Project Navigator | <https://www.openstack.org/software/project-navigator/openstack-components/> | Catálogo canónico de componentes activos consultado directamente (51 entradas). Confirma como activos Heat, Octavia, Ceilometer, Aodh, Barbican, Designate, Manila, Ironic, Masakari, Trove, CloudKitty, Watcher, Magnum, Zaqar y Zun; y fuera del catálogo activo / retirados en gobernanza a **Murano**, **Searchlight**, **Senlin**, **Monasca** y **Vitrage** | 2026-12-22 |
| Calendario y ciclo de versiones | <https://releases.openstack.org/> | Estado de las versiones publicadas y paso de `2024.1` Caracal a *Unmaintained* (`unmaintained/2024.1`) | 2026-12-22 |
| OpenStack 2024.1 Caracal (entregables y restricciones) | <https://releases.openstack.org/caracal/> y <https://releases.openstack.org/constraints/upper/2024.1> | Fecha de publicación (2024-04-03), estado *Unmaintained*, `kolla-ansible` serie `18.x` (`18.0.0`–`18.8.0`), `python-openstackclient` `6.6.0`/`6.6.1`, rama verificada `unmaintained/2024.1`; verificado con `curl -IL` (2026-12-24) que `upper/2024.1` redirige (`301` → `200 OK`) a `https://opendev.org/openstack/requirements/raw/branch/unmaintained/2024.1/upper-constraints.txt` | 2026-12-24 |
| Kolla-Ansible 2024.1 — matriz de soporte | <https://docs.openstack.org/kolla-ansible/2024.1/user/support-matrix.html> | Hosts soportados: Ubuntu 22.04 (Jammy), Ubuntu 24.04 (Noble), Debian 11/12, Rocky Linux 9, CentOS Stream 9 y openEuler 22.03. Un host Ubuntu Noble puede usar imágenes Jammy (por defecto) o Noble (`kolla_base_distro_version: noble` y `distro_python_version: 3.12`) | 2026-12-22 |
| Kolla-Ansible 2024.1 — guía rápida | <https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html> | Mínimos: 2 NIC, 8 GB RAM, 40 GB disco; registro por defecto documentado: `quay.io/openstack.kolla`; mantiene HAProxy y Keepalived activos por defecto incluso en *all-in-one* usando una IP libre en `kolla_internal_vip_address`; variables `network_interface`, `neutron_external_interface`, `kolla_internal_vip_address`; subcomandos `bootstrap-servers`, `prechecks`, `deploy`, `post-deploy` y cliente con `upper-constraints` | 2026-12-23 |
| Kolla-Ansible 2024.1 — guía de HAProxy | <https://docs.openstack.org/kolla-ansible/2024.1/reference/high-availability/haproxy-guide.html> | Confirma que HAProxy y Keepalived están activados por defecto (`enable_haproxy: "yes"`, `enable_keepalived: "yes"`) y documenta que pueden desactivarse fijando ambos en `"no"` (con `kolla_internal_vip_address` igual a la IP del host) | 2026-12-23 |
| Kolla-Ansible 2024.1 — operación y limpieza | <https://docs.openstack.org/kolla-ansible/2024.1/user/operating-kolla.html> | Subcomandos `pull`, `reconfigure`, `stop` y `destroy` | 2026-12-22 |
| Kolla-Ansible 2024.1 — guía multinodo | <https://docs.openstack.org/kolla-ansible/2024.1/user/multinode.html> | Grupos de inventario: `control`, `network`, `compute`, `monitoring`, `storage` | 2026-12-22 |
| Kolla-Ansible 2024.1 — entornos virtuales | <https://docs.openstack.org/kolla-ansible/2024.1/user/virtual-environments.html> | Instalación de `kolla-ansible` y Ansible con `pip` dentro de un `venv` | 2026-12-22 |
| Kolla-Ansible 2024.1 — notas de versión | <https://docs.openstack.org/releasenotes/kolla-ansible/2024.1.html> | Rango `ansible-core>=2.15,<2.16.99` (Ansible 8–9), soporte de Docker y Podman | 2026-12-22 |
| Kolla-Ansible 2024.1 — motor de contenedores | <https://docs.openstack.org/kolla-ansible/2024.1/reference/deployment-and-bootstrapping/container-engine.html> | Variable `kolla_container_engine` (`docker` por defecto, `podman` soportado y migrable) | 2026-12-22 |
| Kolla-Ansible 2024.1 — Neutron | <https://docs.openstack.org/kolla-ansible/2024.1/reference/networking/neutron.html> | Variable `neutron_plugin_agent` (`openvswitch` por defecto; alternativas `ovn` y `linuxbridge`) | 2026-12-22 |
| Kolla-Ansible 2024.1 — Cinder | <https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/cinder-guide.html> | Variable `enable_cinder_backend_lvm` y requisito previo del grupo de volúmenes LVM `cinder-volumes` | 2026-12-22 |
| Kolla-Ansible 2024.1 — Swift | <https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/swift-guide.html> | Preparación de discos con tabla GPT, nombre de partición `KOLLA_SWIFT_DATA`, sistema de archivos XFS con etiqueta `d0`/`d1`/`d2`, generación de anillos (`object`, `account`, `container`) con `swift-ring-builder`, `enable_swift: "yes"` y verificación CLI | 2026-12-22 |
| Kolla-Ansible 2024.1 — CLI (`tools/kolla-ansible`) y colección `openstack.kolla` (`unmaintained/2024.1`) | <https://opendev.org/openstack/kolla-ansible/src/branch/unmaintained/2024.1/tools/kolla-ansible> y <https://opendev.org/openstack/ansible-collection-kolla/src/branch/unmaintained/2024.1> | Confirma que `kolla-ansible` no acepta `-K` directo y usa `EXTRA_OPTS` (`EXTRA_OPTS="--ask-become-pass"`) para pasar opciones a `ansible-playbook`; el rol `openstack.kolla.docker` instala `docker-ce` desde `https://download.docker.com/linux/ubuntu` (`/etc/apt/sources.list.d/docker.sources`) y escribe `"bridge": "none"`, `"iptables": false` e `"ip-forward": false` en `/etc/docker/daemon.json` | 2026-12-24 |
| Registros públicos de imágenes Kolla (Quay.io y Docker Hub) | <https://quay.io/organization/openstack.kolla> y <https://hub.docker.com/u/kolla> | La guía rápida 2024.1 apunta por defecto a `quay.io/openstack.kolla`, mientras que `docker.io/kolla` es el registro heredado. ⚠️ En el laboratorio la elección definitiva queda condicionada a la evidencia reproducible ejecutada en la VM (M2-2 Paso 6.1) | 2026-12-24 |
| DevStack 2024.1 | <https://docs.openstack.org/devstack/2024.1/> | Propósito de desarrollo/evaluación, usuario sin privilegios de `root`, `local.conf` y advertencia de que modifica el sistema | 2026-12-22 |
| Historia y gobernanza de OpenStack | <https://www.openstack.org/foundation/> y <https://governance.openstack.org/> | Origen conjunto de NASA y Rackspace (julio de 2010), primera versión Austin (octubre de 2010), OpenStack Foundation (2012), evolución a OpenInfra Foundation (2020–2021), Comité Técnico (TC), PTL y proyectos retirados | 2026-12-22 |

---

## 2. Documentación por servicio de OpenStack (rama 2024.1 Caracal)

Enlaza siempre la documentación de la versión del laboratorio (`/2024.1/`), **nunca** `/latest/`:

| Recurso | URL | Uso previsto |
|---|---|---|
| Nova 2024.1 | <https://docs.openstack.org/nova/2024.1/> | Módulos M5 y M6; políticas RBAC (`enforce_new_defaults=True` por defecto desde 2023.1); retirada de `os-hypervisors/statistics` en microversión 2.88 |
| Placement 2024.1 | <https://docs.openstack.org/placement/2024.1/> | Registro de inventario de recursos (extraído de Nova en Stein, separado por completo en Train) |
| Neutron 2024.1 | <https://docs.openstack.org/neutron/2024.1/> | Módulos M7 y M8 (`enforce_new_defaults=False` por defecto en 2024.1) |
| Keystone 2024.1 | <https://docs.openstack.org/keystone/2024.1/> | Módulo M4; roles por defecto (`admin`, `member`, `reader`), alcances y `enforce_new_defaults=False` por defecto en 2024.1 |
| Cinder 2024.1 | <https://docs.openstack.org/cinder/2024.1/> | Módulo M9 (`enforce_new_defaults=False` por defecto en 2024.1) |
| Glance 2024.1 | <https://docs.openstack.org/glance/2024.1/> | Módulo M11 (`enforce_new_defaults=False` por defecto en 2024.1) |
| Swift 2024.1 | <https://docs.openstack.org/swift/2024.1/> | Módulo M10 y configuración de anillos y réplicas |
| Horizon 2024.1 | <https://docs.openstack.org/horizon/2024.1/> | Módulos transversales (M3–M12) |
| OpenStackClient (`python-openstackclient`) 2024.1 | <https://docs.openstack.org/python-openstackclient/2024.1/> | Módulo M3 y referencia de comandos |

---

## 3. Estándares, kernel Linux, Ubuntu y Microsoft

| Recurso | URL | Dato que aporta | Fecha de consulta |
|---|---|---|---|
| **NIST SP 800-145** (*The NIST Definition of Cloud Computing*, P. Mell y T. Grance, septiembre de 2011) | <https://csrc.nist.gov/pubs/sp/800/145/final> | Definición de computación en la nube: 5 características esenciales, 3 modelos de servicio (IaaS, PaaS, SaaS) y 4 modelos de despliegue | 2026-12-22 |
| KVM — documentación del kernel Linux | <https://docs.kernel.org/virt/kvm/index.html> | Arquitectura de KVM y dispositivo `/dev/kvm` (M0) | 2026-12-22 |
| QEMU — documentación oficial (`invocation` y `monitor`) | <https://www.qemu.org/docs/master/system/invocation.html> y <https://www.qemu.org/docs/master/system/monitor.html> | `-accel kvm` en solitario fuerza KVM sin retroceso a TCG; `-nographic` multiplexa consola serie y monitor (`Ctrl+A c`); `info kvm` e `info accelerators` confirman el acelerador activo; `system_powerdown` / `quit` | 2026-12-24 |
| CirrOS 0.6.2 (descarga oficial y `MD5SUMS`) | <https://download.cirros-cloud.net/0.6.2/MD5SUMS> | Suma MD5 oficial de `cirros-0.6.2-x86_64-disk.img` (`c8fc807773e5354afe61636071771906`); confirmado que no existe `SHA256SUMS` (`404`) | 2026-12-24 |
| Paquetes oficiales de Ubuntu (`libvirt-daemon`) | <https://packages.ubuntu.com/> | Versión `8.0.0` en Ubuntu 22.04 (Jammy) y `10.0.0` en Ubuntu 24.04 (Noble) | 2026-12-22 |
| Microsoft — virtualización anidada en Hyper-V | <https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/enable-nested-virtualization> | Requisitos por procesador (AMD: Windows 11/Server 2022+, versión de configuración VM 9.3+; Intel: Windows 10/Server 2016+, versión 8.0+); suplantación de direcciones MAC y NAT; otros hipervisores distintos de Hyper-V no están soportados oficialmente; memoria dinámica, guardado de estado y puntos de control en ejecución presentan limitaciones o fallos | 2026-12-22 |
| Microsoft — red NAT en Hyper-V (`New-VMSwitch`, `New-NetNat`) | <https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/setup-nat-network> | Creación de conmutadores internos y NAT; limitación explícita de **una única red NAT (`NetNat`) por host** en Windows | 2026-12-22 |
| Microsoft — puntos de control estándar y de producción | <https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/checkpoints> | Diferencia entre puntos de control estándar (capturan memoria) y de producción (congelación de sistema de archivos) | 2026-12-22 |

---

## 4. Referencias complementarias (no oficiales)

Se citan únicamente como contexto de estudio y **nunca como especificación oficial del examen ni
como única fuente de hechos técnicos**.

| Recurso | URL | Motivo de la clasificación | Fecha de consulta |
|---|---|---|---|
| Catálogo de formación Mirantis (OS100, OS220 y OS250) | <https://training.mirantis.com/> | Proveedor de formación comercial: aporta evidencia indirecta sobre Caracal e indica implementaciones de referencia (OVS, LVM, KVM/QEMU). Su análisis frente al temario oficial vive en [Mirantis frente al examen COA](mirantis-vs-coa.md) | 2026-12-17 y 2026-12-22 |
| Programa formativo C-DAC (*C-DAC Training for OpenStack*) | <https://www.openstack.org/marketplace/training/centre-for-development-of-advanced-computing/c-dac-training-for-openstack/> | Proveedor de formación listado en el OpenStack Marketplace; utilizado como referencia inicial de estructura formativa | 2026-12-22 |

---

## 5. Pendientes de consulta

| Recurso | Prioridad | Motivo |
|---|---|---|
| Respuesta de OpenInfra a la consulta enviada a `cert@openstack.org` (2026-12-20) | Seguimiento informativo | Confirmar textualmente la versión evaluada del examen COA (actualmente inferida como Caracal 2024.1); no bloquea E0, E1 ni E2a |

---

## 6. Política de citación

1. Todo hecho técnico se apoya en **documentación oficial** del proyecto o estándar correspondiente.
2. Cada referencia incluye su **URL** y la **fecha de consulta**.
3. Se distingue explícitamente entre documentación oficial y referencia complementaria.
4. No se copia texto literal de terceros: se parafrasea y se cita la fuente.
5. **No se inventan comandos ni resultados.** Todo comando sin ejecución real queda marcado como
   🟦 Propuesto.
6. Cuando la documentación oficial es ambigua o insuficiente, se declara «⚠️ No verificado» y se
   anota en [Pendientes y suposiciones](../00-requisitos-y-versiones.md#9-pendientes-y-suposiciones).
