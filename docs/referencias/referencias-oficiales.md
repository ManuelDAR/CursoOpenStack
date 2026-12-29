# Referencias oficiales

Todas las referencias se consultaron en la fecha indicada. Este repositorio distingue explícitamente
entre **documentación oficial** y **referencia complementaria**. Los datos que no pueden
verificarse en fuentes oficiales se registran en
[Pendientes y suposiciones](../00-requisitos-y-versiones.md#9-pendientes-y-suposiciones).

> 📘 **Estado:** contenido contrastado con documentación oficial vigente para **OpenStack 2026.1
> Gazpacho**.

---

## 1. OpenInfra Foundation y OpenStack — documentación oficial

| Recurso | URL | Dato que aporta | Fecha de consulta |
|---|---|---|---|
| Certified OpenStack Administrator (COA) | <https://www.openstack.org/coa/> | Formato práctico en inglés, 3 h, 400 USD, sin repetición incluida, 36 meses de vigencia, proctorizado en línea. Bajo «OpenStack release being tested» aparece una imagen de Caracal sin texto explícito (versión del examen **inferida**; consulta enviada a `cert@openstack.org` el 2026-12-20 sin respuesta a la fecha) | 2026-12-17 |
| COA exam requirements | <https://www.openstack.org/coa/requirements/> | Dominios, pesos (Compute 35 %, Networking 30 %, Identity 15 %, Block Storage 10 %, Object Storage 5 %, Image Management 5 %) y lista oficial de tareas; confirma que Heat, Octavia y Ceilometer/Aodh no están en el examen | 2026-12-22 |
| Candidate Handbook (PDF, v3.0, vigente desde 2025-08-14) | <https://www.openstack.org/assets/coa/The-OpenStack-Foundation-Certification-Candidate-Handbook.pdf> | Políticas, requisitos técnicos y reglas del examen; no declara textualmente la versión de OpenStack evaluada. SHA-256 verificado: `DE0DD7BEB3899688A57AE8DEF1DD3EAB2C93C9617EDED3D834F72FF41C7A45D6` (copia local conservada fuera de Git mediante `local-*` por derechos de autor) | 2026-12-22 |
| OpenStack Project Navigator | <https://www.openstack.org/software/project-navigator/openstack-components/> | Catálogo canónico de componentes activos consultado directamente (51 entradas). Confirma como activos Heat, Octavia, Ceilometer, Aodh, Barbican, Designate, Manila, Ironic, Masakari, Trove, CloudKitty, Watcher, Magnum, Zaqar y Zun; y fuera del catálogo activo / retirados en gobernanza a **Murano**, **Searchlight**, **Senlin**, **Monasca** y **Vitrage** | 2026-12-22 |
| Calendario y ciclo de versiones | <https://releases.openstack.org/> | Estado de las series publicadas, ciclo SLURP (`2025.1 → 2026.1`, saltando `2025.2`) y estado *Maintained* de `2026.1` Gazpacho hasta el 2027-10-27 | 2026-12-26 |
| OpenStack 2026.1 Gazpacho (entregables y restricciones) | <https://releases.openstack.org/gazpacho/> y <https://releases.openstack.org/constraints/upper/2026.1> | Fecha de publicación (2026-04-01), SLURP *Maintained*, `kolla-ansible` y `kolla` serie `22.x` (`22.0.0`–`22.2.0`), `ansible-collection-kolla` `9.x` (`9.0.0`–`9.2.0`), rama `stable/2026.1`; `upper/2026.1` responde `200 OK` (redirige a `opendev.org/openstack/requirements/raw/branch/stable/2026.1/upper-constraints.txt`) y fija `python-openstackclient===9.0.1`, `openstacksdk===4.10.0`, `osc-lib===4.4.0`, `oslo.policy===5.0.0` | 2026-12-26 |
| Kolla-Ansible 2026.1 — matriz de soporte | <https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html> | Hosts soportados: **Ubuntu 24.04 LTS (Noble)**, Debian 13 (Trixie), Rocky Linux 10 y CentOS Stream 10. **Ubuntu 22.04 (Jammy) retirado en 2025.1** | 2026-12-26 |
| Kolla-Ansible 2026.1 — guía rápida | <https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html> | Mínimos: 2 NIC, 8 GB RAM, 40 GB disco; dependencias APT incluyendo `libdbus-glib-1-dev`; instalación desde `@stable/2026.1`; imágenes en `quay.io/openstack.kolla` (`2026.1-ubuntu-noble`); sintaxis `kolla-ansible <subcomando> -i ./all-in-one`; `post-deploy` genera `/etc/kolla/clouds.yaml` (y `admin-openrc.sh`); cliente con `upper/2026.1` | 2026-12-26 |
| Kolla-Ansible 2026.1 — guía de HAProxy | <https://docs.openstack.org/kolla-ansible/2026.1/reference/high-availability/haproxy-guide.html> | Confirma que HAProxy y Keepalived están activados por defecto (`enable_haproxy: true`, `enable_keepalived: true`) y documenta que pueden desactivarse fijando ambos en `false` (con `kolla_internal_vip_address` igual a la IP del host) | 2026-12-26 |
| Kolla-Ansible 2026.1 — operación y limpieza | <https://docs.openstack.org/kolla-ansible/2026.1/user/operating-kolla.html> | Rango `'ansible-core>=2.19,<2.20.99'` (Ansible 12–13); subcomandos `pull`, `prechecks`, `deploy`, `post-deploy`, `reconfigure`, `stop`, `destroy`, `mariadb-recovery`, `validate-config` y `tools/cleanup-*` | 2026-12-26 |
| Kolla-Ansible 2026.1 — guía multinodo | <https://docs.openstack.org/kolla-ansible/2026.1/user/multinode.html> | Grupos de inventario: `control`, `network`, `compute`, `monitoring`, `storage` (con `[cinder-volume-lvm]` → `storage` en 2026.1) | 2026-12-26 |
| Kolla-Ansible 2026.1 — entornos virtuales | <https://docs.openstack.org/kolla-ansible/2026.1/user/virtual-environments.html> | Instalación de `kolla-ansible` y Ansible dentro de un `venv` (PEP 668 en Ubuntu 24.04) | 2026-12-26 |
| Kolla-Ansible 2026.1 — `bootstrap-servers` | <https://docs.openstack.org/kolla-ansible/2026.1/reference/deployment-and-bootstrapping/bootstrap-servers.html> | Rol `baremetal`: configuración de `/etc/hosts`, usuario `kolla`, repositorio oficial de Docker CE (`download.docker.com`), AppArmor para `libvirtd`, `daemon.json` y registro por defecto `quay.io/openstack.kolla` | 2026-12-26 |
| Kolla-Ansible — notas de versión `2025.1`, `2025.2` y `2026.1` | <https://docs.openstack.org/releasenotes/kolla-ansible/2025.1.html>, <https://docs.openstack.org/releasenotes/kolla-ansible/2025.2.html> y <https://docs.openstack.org/releasenotes/kolla-ansible/2026.1.html> | Retirada de despliegue de **Swift** y de Ubuntu 22.04 Jammy (`2025.1`); activación automática de **ProxySQL** con MariaDB (`2025.2`); retirada de **Linux Bridge**, uWSGI unificado para todas las API, reestructuración a `kolla_toolbox`/`cron`/`kolla_logs`, grupos `[cinder-volume-lvm]`, `virtlogd` en `nova_libvirt` y Ansible 12–13 (`2026.1`) | 2026-12-26 |
| Kolla-Ansible 2026.1 — Neutron | <https://docs.openstack.org/kolla-ansible/2026.1/reference/networking/neutron.html> | Variable `neutron_plugin_agent` (`openvswitch` por defecto; alternativa `ovn`; `linuxbridge` retirado) y contenedores envoltorio (`neutron_agents_wrappers: true`) | 2026-12-26 |
| Kolla-Ansible 2026.1 — Cinder | <https://docs.openstack.org/kolla-ansible/2026.1/reference/storage/cinder-guide.html> | Variable `enable_cinder_backend_lvm: true`, grupo de volúmenes LVM `cinder-volumes`, contenedores `tgtd` e `iscsid`, y configuración de copias de seguridad (Ceph/NFS/S3) | 2026-12-26 |
| Kolla-Ansible 2026.1 — MariaDB | <https://docs.openstack.org/kolla-ansible/2026.1/reference/databases/mariadb-guide.html> | Clúster MariaDB/Galera con balanceo por **ProxySQL** por defecto (`enable_proxysql: "{{ enable_mariadb }}"`) | 2026-12-26 |
| Kolla-Ansible 2026.1 — Nova y libvirt | <https://docs.openstack.org/kolla-ansible/2026.1/reference/compute/nova-guide.html> y <https://docs.openstack.org/kolla-ansible/2026.1/reference/compute/libvirt-guide.html> | `nova_compute_virt_type: "kvm"` por defecto (alternativa `qemu`), consolas `novnc`/`spice` y contenedor `nova_libvirt` con `virtlogd` | 2026-12-26 |
| Kolla-Ansible 2026.1 — código fuente (`stable/2026.1`) y colección `openstack.kolla` (`stable/2026.1`) | <https://opendev.org/openstack/kolla-ansible/src/branch/stable/2026.1> y <https://opendev.org/openstack/ansible-collection-kolla/src/branch/stable/2026.1> | CLI Python (`cliff`: `kolla_ansible/ansible.py`, `cli/commands.py`, `utils.py`) sin `-K` ni `EXTRA_OPTS` → usar `ANSIBLE_BECOME_ASK_PASS=true`; `prechecks/tasks/registry_checks.yml` exige `--use-test-images` con `quay.io/openstack.kolla`; `common.yml` (`kolla_container_engine: docker` o `podman`); `cinder.yml` (`enable_cinder_backup: true` por defecto con driver `ceph`); `post-deploy.yml` genera `clouds.yaml` y `admin-openrc.sh`; rol `docker` configura `docker.sources`, `"bridge": "none"`, `"iptables": false` y soporte para *snapshotter* `containerd`/`overlayfs` | 2026-12-26 |
| Registro público de imágenes Kolla (`quay.io/openstack.kolla`) | <https://quay.io/organization/openstack.kolla> | Registro por defecto en 2026.1; 29 imágenes núcleo verificadas vía API con etiqueta `2026.1-ubuntu-noble` el 2026-12-26 (sin imágenes `2026.1` de `swift-*`; `docker.io/kolla` sin etiquetas `2026.1`) | 2026-12-26 |
| DevStack 2026.1 | <https://docs.openstack.org/devstack/2026.1/> | Propósito de desarrollo/evaluación, usuario sin privilegios de `root`, `local.conf`, advertencia de que modifica el sistema y opción auxiliar para practicar Swift fuera de Kolla-Ansible | 2026-12-26 |
| Historia y gobernanza de OpenStack | <https://www.openstack.org/foundation/> y <https://governance.openstack.org/> | Origen conjunto de NASA y Rackspace (julio de 2010), primera versión Austin (octubre de 2010), OpenStack Foundation (2012), evolución a OpenInfra Foundation (2020–2021), Comité Técnico (TC), PTL y proyectos retirados | 2026-12-22 |

---

## 2. Documentación por servicio de OpenStack (rama 2026.1 Gazpacho)

Enlaza siempre la documentación de la versión activa del laboratorio (`/2026.1/`), **nunca**
`/latest/`:

| Recurso | URL | Uso previsto |
|---|---|---|
| Nova 2026.1 | <https://docs.openstack.org/nova/2026.1/> | Módulos M5 y M6; políticas RBAC (`enforce_new_defaults=True` y `enforce_scope=True` por defecto); retirada de `os-hypervisors/statistics` en microversión 2.88 |
| Placement 2026.1 | <https://docs.openstack.org/placement/2026.1/> | Registro de inventario de recursos (extraído de Nova en Stein, separado por completo en Train) |
| Neutron 2026.1 | <https://docs.openstack.org/neutron/2026.1/> | Módulos M7 y M8 (`enforce_new_defaults=True` y `enforce_scope=True` por defecto en 2026.1; mecanismo `linuxbridge` retirado) |
| Keystone 2026.1 | <https://docs.openstack.org/keystone/2026.1/> | Módulo M4; roles por defecto (`admin`, `member`, `reader`), alcances y `enforce_new_defaults=True` / `enforce_scope=True` por defecto en 2026.1 |
| Cinder 2026.1 | <https://docs.openstack.org/cinder/2026.1/> | Módulo M9 (`enforce_new_defaults=False` y `enforce_scope=False` todavía sobrescritos en `cinder/policy.py` en 2026.1) |
| Glance 2026.1 | <https://docs.openstack.org/glance/2026.1/> | Módulo M11 (`enforce_new_defaults=True` y `enforce_scope=True` por defecto en 2026.1) |
| Swift 2026.1 | <https://docs.openstack.org/swift/2026.1/> | Módulo M10 (referencia oficial del servicio independiente; despliegue retirado de Kolla-Ansible en 2025.1) |
| Horizon 2026.1 | <https://docs.openstack.org/horizon/2026.1/> | Módulos transversales (M3–M12) |
| OpenStackClient (`python-openstackclient`) 2026.1 | <https://docs.openstack.org/python-openstackclient/2026.1/> | Módulo M3 y referencia de comandos (`9.0.1` en `upper/2026.1`) |

---

## 3. Estándares, Ansible, kernel Linux, Ubuntu y Microsoft

| Recurso | URL | Dato que aporta | Fecha de consulta |
|---|---|---|---|
| **NIST SP 800-145** (*The NIST Definition of Cloud Computing*, P. Mell y T. Grance, septiembre de 2011) | <https://csrc.nist.gov/pubs/sp/800/145/final> | Definición de computación en la nube: 5 características esenciales, 3 modelos de servicio (IaaS, PaaS, SaaS) y 4 modelos de despliegue | 2026-12-22 |
| **Ansible (`ansible-core` 2.19)** — configuración de escalado de privilegios | <https://docs.ansible.com/ansible/latest/reference_appendices/config.html#default-become-ask-pass> | Variable de entorno `ANSIBLE_BECOME_ASK_PASS` y parámetro `[privilege_escalation] become_ask_pass` (verificados en `lib/ansible/config/base.yml` de `stable-2.19`) para solicitar la contraseña `sudo` de forma interactiva | 2026-12-26 |
| KVM — documentación del kernel Linux | <https://docs.kernel.org/virt/kvm/index.html> | Arquitectura de KVM y dispositivo `/dev/kvm` (M0) | 2026-12-22 |
| QEMU — documentación oficial (`invocation` y `monitor`) | <https://www.qemu.org/docs/master/system/invocation.html> y <https://www.qemu.org/docs/master/system/monitor.html> | `-accel kvm` en solitario fuerza KVM sin retroceso a TCG; `-nographic` multiplexa consola serie y monitor (`Ctrl+A c`); `info kvm` e `info accelerators` confirman el acelerador activo; `system_powerdown` / `quit` | 2026-12-24 |
| CirrOS 0.6.2 (descarga oficial y `MD5SUMS`) | <https://download.cirros-cloud.net/0.6.2/MD5SUMS> | Suma MD5 oficial de `cirros-0.6.2-x86_64-disk.img` (`c8fc807773e5354afe61636071771906`); confirmado que no existe `SHA256SUMS` (`404`) | 2026-12-24 |
| Paquetes oficiales de Ubuntu (`libvirt-daemon`) | <https://packages.ubuntu.com/> | Versión `10.0.0` en Ubuntu 24.04 (Noble) | 2026-12-22 |
| Microsoft — virtualización anidada en Hyper-V | <https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/enable-nested-virtualization> | Requisitos por procesador (AMD: Windows 11/Server 2022+, versión de configuración VM 9.3+; Intel: Windows 10/Server 2016+, versión 8.0+); suplantación de direcciones MAC y NAT; otros hipervisores distintos de Hyper-V no están soportados oficialmente; memoria dinámica, guardado de estado y puntos de control en ejecución presentan limitaciones o fallos | 2026-12-22 |
| Microsoft — red NAT en Hyper-V (`New-VMSwitch`, `New-NetNat`) | <https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/setup-nat-network> | Creación de conmutadores internos y NAT; limitación explícita de **una única red NAT (`NetNat`) por host** en Windows | 2026-12-22 |
| Microsoft — puntos de control estándar y de producción | <https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/checkpoints> | Diferencia entre puntos de control estándar (capturan memoria) y de producción (congelación de sistema de archivos) | 2026-12-22 |

---

## 4. Referencias complementarias (no oficiales)

Se citan únicamente como contexto de estudio y **nunca como especificación oficial del examen ni
como única fuente de hechos técnicos**.

| Recurso | URL | Motivo de la clasificación | Fecha de consulta |
|---|---|---|---|
| Catálogo de formación Mirantis (OS100, OS220 y OS250) | <https://training.mirantis.com/> | Proveedor de formación comercial: aporta evidencia indirecta sobre el temario COA e indica implementaciones de referencia (OVS, LVM, KVM/QEMU). Su análisis frente al temario oficial vive en [Mirantis frente al examen COA](mirantis-vs-coa.md) | 2026-12-17 y 2026-12-22 |
| Programa formativo C-DAC (*C-DAC Training for OpenStack*) | <https://www.openstack.org/marketplace/training/centre-for-development-of-advanced-computing/c-dac-training-for-openstack/> | Proveedor de formación listado en el OpenStack Marketplace; utilizado como referencia inicial de estructura formativa | 2026-12-22 |

---

## 5. Pendientes de consulta

| Recurso | Prioridad | Motivo |
|---|---|---|
| Respuesta de OpenInfra a la consulta enviada a `cert@openstack.org` (2026-12-20) | Seguimiento informativo | Confirmar textualmente la versión evaluada del examen COA (actualmente inferida como Caracal 2024.1; el laboratorio opera en 2026.1 Gazpacho); no bloquea E0, E1 ni E2a |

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
