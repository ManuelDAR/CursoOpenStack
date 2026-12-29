# M2-2 · OpenStack 2026.1 todo en uno sobre Hyper-V (Perfil A · Fase E2a)

> 🟦 **Estado: propuesto (instalación nueva sobre OpenStack 2026.1 Gazpacho; sin despliegue
> todavía).** Guía paso a paso para desplegar **OpenStack 2026.1 Gazpacho (SLURP)** en modalidad
> **todo en uno (*all-in-one*)** sobre la máquina virtual limpia preparada en
> [M2-1 · Host Hyper-V](m2-1-host-hyperv.md), incluyendo **Keystone, Nova/Placement, Neutron
> (ML2/OVS), Glance, Cinder (LVM), MariaDB + ProxySQL, HAProxy + Keepalived y Horizon**. Archiva
> todas las salidas reales en [evidencias/2026.1/](../../evidencias/2026.1/README.md).

> **Instalación nueva y seguridad del laboratorio.** OpenStack **2026.1 Gazpacho** está en estado
> *Maintained* hasta el 2027-10-27, pero las imágenes de `quay.io/openstack.kolla` están pensadas
> para evaluación y pruebas (no para producción). Este despliegue es una **instalación nueva** (no
> una actualización desde Caracal 2024.1; consulta
> [CARACAL-2024.1-ESTADO.md](../historico/CARACAL-2024.1-ESTADO.md)): **nunca expongas Horizon ni
> las API a Internet**, usa contraseñas exclusivas y no almacenes datos reales ni sensibles.

> **Referencia central y neutralidad de hardware:** consulta versiones, fuentes y perfiles en
> [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261).
> El host de laboratorio puede ser **Intel** o **AMD** y cambiar entre ejecuciones: ninguna
> comprobación exige un fabricante concreto ni el modelo del equipo. Los pasos destructivos llevan
> la marca **⛔ PIDE CONFIRMACIÓN AL AUTOR**.

---

## Paso 1 · Instalación de Ubuntu 24.04 LTS (Noble) y comprobación de red

Instala **Ubuntu 24.04 LTS (Noble)** en la VM limpia creada en M2-1. **Ubuntu 22.04 LTS (Jammy)
dejó de estar soportado en Kolla-Ansible a partir de la serie 2025.1** (fuente:
[matriz de soporte 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html),
consultada el 2026-12-26). Existen **dos variantes de instalación** válidas:

| Variante | Cómo se aprovisiona | Archivo de Netplan típico | Detalle operativo importante |
|---|---|---|---|
| **A · Instalador Ubuntu Server 24.04 (ISO)** | Instalación interactiva paso a paso | `/etc/netplan/00-installer-config.yaml` | La configuración estática queda persistida directamente por Subiquity |
| **B · Imagen cloud 24.04 (*cloud image* + `seed.iso` / `cloud-init`)** | Disco base cloud (`cloudimg-rootfs`) + ISO `CIDATA` (el asistente [`02-crear-vms-lab.ps1`](../../scripts/hyperv/02-crear-vms-lab.ps1) permite copiar/redimensionar la plantilla VHDX o dejar la ranura OS libre para adjuntarla/exponerla después) | `/etc/netplan/50-cloud-init.yaml` | `cloud-init` genera el YAML de red a partir del `network-config` del `seed.iso`. Si editas Netplan manualmente, conviene crear `/etc/cloud/cloud.cfg.d/99-disable-network-config.cfg` (`network: {config: disabled}`) o definir la IP fija en `seed.iso` para evitar reversiones en reinicios |

Asigna a **NIC1** (`lab-mgmt`) una IP estática parametrizada **`<IP_VM>/24`** (por ejemplo
`172.16.10.2/24` o `172.16.10.10/24`, puerta de enlace `172.16.10.1`, DNS válido) y deja **NIC2**
(`lab-provider`) **activa (`UP`) y sin dirección IPv4**.

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** usuario estándar (`sudo` para aplicar
> Netplan) · **Reversión:** restaurar el archivo YAML anterior en `/etc/netplan/` y ejecutar
> `sudo netplan apply` · **Evidencia esperada:**
> `evidencias/2026.1/<AAAA-MM-DD>_m2-2-paso1_so-red-discos_lab-aio.md`.

```bash
# 🟦 PROPUESTO — verificación de SO, red, conectividad y discos (solo lectura)
lsb_release -a        # debe mostrar Ubuntu 24.04.x LTS (noble)
ip -br addr           # NIC1 con <IP_VM>/24; NIC2 UP SIN IPv4
ip route              # default via 172.16.10.1
ping -c 3 172.16.10.1 # Informativo: 100 % pérdida NO bloquea el paso si hay salida a Internet
ping -c 3 1.1.1.1     # Comprobación de enrutamiento y NAT por IP (sin depender de DNS)
ping -c 3 archive.ubuntu.com  # Comprobación de resolución DNS + salida a Internet por nombre
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINT
```

> **Sobre el `ping` a la puerta de enlace (`172.16.10.1`):** una pérdida del 100 % hacia
> `172.16.10.1` **no bloquea el Paso 1** siempre que funcionen las comprobaciones de salida a
> Internet por IP (`1.1.1.1`) y por nombre (`archive.ubuntu.com`). La causa más probable es que el
> cortafuegos de Windows bloquee ICMP Echo Request entrante en `vEthernet (lab-mgmt)` mientras
> permite el tráfico NAT saliente (ver fila en
> [Diagnóstico rápido](#diagnóstico-rápido-de-incidencias-frecuentes-e2a)).

---

## Paso 2 · Usuario no root, SSH por clave, nombre de host y NTP

> **Se ejecuta en:** VM Linux (`lab-aio`, y generación de clave en host Windows) · **Privilegios:**
> `sudo` en la VM · **Reversión:** revertir `/etc/hosts`, `/etc/ssh/sshd_config.d/` o `chrony.conf`
> · **Evidencia esperada:** `evidencias/2026.1/<AAAA-MM-DD>_m2-2-paso2_hostname-hosts-ntp_lab-aio.md`.

1. Crea o utiliza un usuario estándar con permisos `sudo` (no operes como `root`).
2. Copia tu clave pública SSH desde el host Windows (`ssh-copy-id` o `~/.ssh/authorized_keys`),
   comprueba que entras por clave y desactiva la autenticación por contraseña en SSH
   (`/etc/ssh/sshd_config.d/99-lab-hardening.conf`: `PasswordAuthentication no`; comprueba luego
   con `sudo sshd -T | grep -E 'passwordauthentication|pubkeyauthentication|permitrootlogin'`).
3. Asegura coherencia entre `hostname` y `/etc/hosts` usando la IP real **`<IP_VM>`**:

```bash
# 🟦 PROPUESTO — en la VM Linux (sustituye <IP_VM> por la IP real de NIC1)
sudo hostnamectl set-hostname lab-aio
# Añade en /etc/hosts (evitando duplicados): <IP_VM> lab-aio
grep -E 'lab-aio' /etc/hosts
```

4. Instala y comprueba **`chrony`** (tras desactivar *Time Synchronization* / *Sincronización de
   hora* en Hyper-V en M2-1 §A.6):

```bash
# 🟦 PROPUESTO — en la VM Linux
sudo apt update && sudo apt install -y chrony
sudo systemctl enable --now chrony
chronyc tracking
chronyc sources -v
```

*(Nota: un `Skew` alto justo al arrancar `chrony` es normal; repite `chronyc tracking` pasados unos
minutos y archiva la lectura estable.)*

---

## Paso 3 · Verificación obligatoria de KVM anidado (puerta bloqueante)

**Sin completar con éxito ambas partes de este paso no despliegues OpenStack.** Los comandos
completos (sin duplicación en esta guía) viven en
**[Lab M2-1-01 · Verificación obligatoria de KVM anidado](../../labs/m2-entorno/m2-1-01-verificacion-kvm-anidado/README.md)**.

**Resultado mínimo esperado antes de desplegar:**

1. **Kernel y dispositivo KVM:**
   - **Host de laboratorio (Intel):** `lscpu` muestra `VT-x`, `grep -Ec '(vmx|svm)' /proc/cpuinfo`
     devuelve `> 0`, `lsmod` muestra `kvm` + `kvm_intel`.
   - **Host de laboratorio (AMD):** `lscpu` muestra `AMD-V`, `grep -Ec '(vmx|svm)' /proc/cpuinfo`
     devuelve `> 0`, `lsmod` muestra `kvm` + `kvm_amd`.
   - En ambos casos: `/dev/kvm` presente (`root:kvm`) y `kvm-ok` devuelve
     `KVM acceleration can be used`.
   - **Evidencia esperada:** `evidencias/2026.1/<AAAA-MM-DD>_m2-1-01_kvm-anidado_lab-aio.md`.
2. **Prueba activa de arranque QEMU con KVM forzado:**
   - Integridad de CirrOS 0.6.2 verificada contra `MD5SUMS`, arranque con
     `qemu-system-x86_64 -accel kvm` (sin retroceso a TCG), tiempo hasta `cirros login:`
     registrado, `info kvm` → `kvm support: enabled` e `info accelerators` → `[kvm]` en el monitor
     de QEMU, y apagado limpio.
   - **Evidencia esperada:** `evidencias/2026.1/<AAAA-MM-DD>_m2-1-01_arranque-qemu-kvm_lab-aio.md`.

---

## Paso 4 · Entorno virtual, Ansible 12–13 y Kolla-Ansible (`stable/2026.1`)

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** `sudo` para paquetes `apt`, usuario
> estándar para el `venv` · **Reversión:** borrar `~/venv-kolla` · **Evidencia esperada:**
> `evidencias/2026.1/<AAAA-MM-DD>_m2-2-paso4_venv-kolla-ansible_lab-aio.md`.

> **Novedades verificadas de 2026.1 (consultadas el 2026-12-26):**
> - Dependencia APT añadida en la [guía rápida 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html):
>   **`libdbus-glib-1-dev`**. Ya no hacen falta `parted` ni `xfsprogs` al no desplegarse Swift.
> - Requisitos en `requirements.txt` de `stable/2026.1`: **`ansible-core>=2.19,!=2.19.0,<2.21`**
>   (Ansible 12–13) y **Python `>= 3.11`** (Ubuntu 24.04 trae Python 3.12).
> - `https://releases.openstack.org/constraints/upper/2026.1` responde **`200 OK`** (redirige a
>   `https://opendev.org/openstack/requirements/raw/branch/stable/2026.1/upper-constraints.txt`) y
>   fija **`python-openstackclient===9.0.1`**.

```bash
# 🟦 PROPUESTO — dependencias del controlador en la VM (Ubuntu 24.04 LTS Noble)
sudo apt update
sudo apt install -y git python3-dev libffi-dev gcc libssl-dev libdbus-glib-1-dev python3-venv lvm2

python3 -m venv ~/venv-kolla
source ~/venv-kolla/bin/activate
pip install -U pip

# Rango verificado para Kolla-Ansible 2026.1 (Ansible 12–13, evita 2.19.0)
pip install 'ansible-core>=2.19,!=2.19.0,<2.20.99'

# Kolla-Ansible 2026.1 desde la rama oficial stable/2026.1 (serie 22.x)
pip install git+https://opendev.org/openstack/kolla-ansible@stable/2026.1

# Cliente OpenStack alineado con Gazpacho 2026.1 (9.0.1) mediante upper-constraints oficiales
pip install python-openstackclient -c https://releases.openstack.org/constraints/upper/2026.1

# Instalar dependencias de colecciones de Ansible (ansible-collection-kolla 9.x) y plantillas
kolla-ansible install-deps
sudo mkdir -p /etc/kolla
sudo chown "$USER:$USER" /etc/kolla
cp -r ~/venv-kolla/share/kolla-ansible/etc_examples/kolla/* /etc/kolla/
cp ~/venv-kolla/share/kolla-ansible/ansible/inventory/all-in-one ~/all-in-one

kolla-ansible --version
ansible --version
ansible-galaxy collection list | grep -i kolla
openstack --version
```

---

## Paso 5 · Preparación del disco de Cinder (grupo de volúmenes LVM `cinder-volumes`)

> **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de ejecutar `pvcreate` o `vgcreate`. Comprueba primero con
> `lsblk` qué dispositivo (`/dev/sdX`) corresponde exactamente al disco de Cinder para **no borrar
> jamás el disco del sistema operativo**.

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** `sudo` · **Reversión:**
> `sudo vgremove cinder-volumes && sudo pvremove /dev/sdX` · **Evidencia esperada:**
> `evidencias/2026.1/<AAAA-MM-DD>_m2-2-paso5_cinder-lvm_lab-aio.md`.

```bash
# 🟦 PROPUESTO — ⛔ PIDE CONFIRMACIÓN AL AUTOR (sustituir /dev/sdb por el disco Cinder real)
lsblk
sudo pvcreate /dev/sdb
sudo vgcreate cinder-volumes /dev/sdb
sudo vgs
```

> **Por qué no hay Paso 5.2 de discos XFS para Swift:** Kolla-Ansible eliminó el soporte para
> desplegar Swift en la serie `2025.1`. El dominio Object Storage (5 % del COA) se cubre en
> [M10 · Object Storage (Swift)](../coa/m10-object-storage-swift.md) mediante teoría 2026.1 y rutas
> auxiliares opcionales fuera de Kolla-Ansible.

---

## Paso 6 · Comprobación de imágenes en Quay.io y configuración de `/etc/kolla/globals.yml`

En Kolla-Ansible 2026.1 (`ansible/group_vars/all/common.yml`), el registro por defecto es
**`quay.io/openstack.kolla`** y, con `kolla_base_distro: "ubuntu"`, la etiqueta generada
automáticamente es **`2026.1-ubuntu-noble`** (verificadas 29 imágenes núcleo activas el 2026-12-26).

### 6.1 Comprobación reproducible desde la VM (solo lectura)

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** usuario estándar · **Evidencia
> esperada:** `evidencias/2026.1/<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`.

```bash
# 🟦 PROPUESTO — confirmar conectividad y etiquetas 2026.1-ubuntu-noble desde la propia VM
for img in keystone nova-api neutron-server cinder-volume proxysql horizon; do
    echo "=== quay.io/openstack.kolla/${img} (etiquetas 2026.1-ubuntu-noble) ==="
    curl -fsSL "https://quay.io/api/v1/repository/openstack.kolla/${img}/tag/?filter_tag_name=like:2026.1-ubuntu-noble" \
        | python3 -c "import sys,json; d=json.load(sys.stdin); print([(t['name'], t.get('last_modified','')) for t in d.get('tags',[])])"
done
```

### 6.2 Configuración de `/etc/kolla/globals.yml`

Usa la plantilla [config/hyperv/globals.yml.example](../../config/hyperv/globals.yml.example) como
base. Fíjate en tres puntos específicos de **Kolla-Ansible 2026.1**:

1. **No declares `distro_python_version`** (variable eliminada en 2026.1) ni `enable_swift`
   (retirado en 2025.1).
2. **Fija explícitamente `enable_cinder_backup: false`**: en 2026.1 su valor por defecto es `true`
   con `cinder_backup_driver: "ceph"`, lo que falla en un laboratorio LVM sin Ceph.
3. **ProxySQL** se activa automáticamente junto con MariaDB (`enable_proxysql: "{{ enable_mariadb }}"`),
   sin configuración manual adicional.

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Archivo:** `/etc/kolla/globals.yml` (sin contraseñas).

```yaml
---
# ── Registro e identidad (OpenStack 2026.1 Gazpacho) ─────
# Valores por defecto de Kolla-Ansible 2026.1 (etiqueta generada: 2026.1-ubuntu-noble)
docker_registry: "quay.io"
docker_namespace: "openstack.kolla"
kolla_base_distro: "ubuntu"
openstack_release: "2026.1"

# ── Motor de contenedores ────────────────────────────────
kolla_container_engine: "docker"        # valor por defecto en 2026.1 (podman soportado)

# ── Red (esquema de 2 NIC) ───────────────────────────────
network_interface: "eth0"               # sustituir por nombre real de NIC1 (lab-mgmt)
neutron_external_interface: "eth1"      # sustituir por nombre real de NIC2 (lab-provider, SIN IP)
kolla_internal_vip_address: "172.16.10.250"   # IP libre en 172.16.10.0/24 (distinta de <IP_VM>)

# HAProxy y Keepalived: valores por defecto (true) en la guía rápida all-in-one y en la guía
# de HAProxy de Kolla-Ansible 2026.1. Alternativa oficial sin VIP dedicada: fijar enable_haproxy:
# false y enable_keepalived: false asignando a kolla_internal_vip_address la IP real de NIC1.
enable_haproxy: true

# ── Mecanismo de red ML2/OVS explícito ───────────────────
# Opciones válidas en 2026.1: openvswitch (defecto) u ovn (linuxbridge retirado)
neutron_plugin_agent: "openvswitch"

# ── Cómputo (exige haber superado el Paso 3) ─────────────
nova_compute_virt_type: "kvm"

# ── Almacenamiento: Cinder (LVM, sin Ceph) ───────────────
enable_cinder: true
enable_cinder_backend_lvm: true
enable_cinder_backup: false             # en 2026.1 por defecto es true con driver ceph

# ── Optimización opcional de RAM (Heat no entra en el COA)
enable_heat: false

# ── Seguridad del laboratorio aislado ────────────────────
kolla_enable_tls_internal: false
kolla_enable_tls_external: false
```

---

## Paso 7 · Generación y protección de contraseñas

> **Se ejecuta en:** VM Linux (`lab-aio`, `venv-kolla` activo) · **Privilegios:** usuario propietario
> de `/etc/kolla` (`chmod 600`) · **Seguridad:** `/etc/kolla/passwords.yml` **nunca** se copia al
> repositorio, **nunca** se imprime su contenido en evidencias ni se reutilizan sus valores fuera
> del laboratorio · **Evidencia esperada:**
> `evidencias/2026.1/<AAAA-MM-DD>_m2-2-pasos6-7_globals-passwords_lab-aio.md` (solo permisos de
> `passwords.yml` y contenido sin secretos de `globals.yml`).

```bash
# 🟦 PROPUESTO
source ~/venv-kolla/bin/activate
kolla-genpwd
chmod 600 /etc/kolla/passwords.yml
ls -l /etc/kolla/passwords.yml
```

---

## Paso 7.5 · Preflight de `dbus` y `docker` (antes y después de `bootstrap-servers`)

> 🟦 **Propuesto (obligatorio antes de `bootstrap-servers` y antes de `prechecks`/`deploy`).**
> Automatizado en solo lectura por [`scripts/03-preflight-kolla.sh`](../../scripts/03-preflight-kolla.sh).
> **Evidencia esperada:** `evidencias/2026.1/<AAAA-MM-DD>_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md`
> (el script guarda primero con prefijo `local-` para que revises privacidad y escribas tu
> interpretación antes de renombrarlo).

### Qué instala `bootstrap-servers` para Docker en Ubuntu 24.04 (verificado en `ansible-collection-kolla` 9.x / `stable/2026.1`)

Según el rol `openstack.kolla.docker` (`stable/2026.1`, verificado el 2026-12-26), con
`enable_docker_repo: true` (por defecto):

1. Instala `ca-certificates` y `gnupg`, descarga la clave GPG desde
   `https://download.docker.com/linux/ubuntu/gpg` en `/etc/apt/keyrings/docker.asc` y crea el
   repositorio DEB822 `/etc/apt/sources.list.d/docker.sources` apuntando a
   **`https://download.docker.com/linux/ubuntu`** (`Suites: noble`, `Components: stable`).
2. Enmascara temporalmente `docker.service` durante la instalación APT e instala **`docker-ce`**
   (`docker-ce-cli` y `containerd.io`) junto con **`apparmor`**.
3. Escribe `/etc/docker/daemon.json` con **`"iptables": false`**, **`"bridge": "none"`** y
   **`"ip-forward": false`** (para que Neutron/OVS controle las reglas de red).
4. Detecta automáticamente si Docker emplea el *snapshotter* de `containerd` (`overlayfs` /
   `io.containerd.snapshotter.v1`, presente en Docker 29+) y configura `/etc/containerd/config.toml`
   antes de desenmascarar, habilitar y arrancar `docker.service` mediante `systemd` (`dbus`).
5. Retira paquetes conflictivos de Ubuntu (`lxd`, `lxc`, `open-iscsi`) e instala el SDK de Python
   para Docker.

### 7.5.1 Preflight previo a `bootstrap-servers` (`--phase pre`, solo lectura)

Comprueba que **`dbus`** está instalado y activo (paquete, `systemctl`, `busctl`) y que **no
existen restos conflictivos** de Docker (`docker.io`, `docker-doc`, `docker-compose`,
`docker-compose-v2`, `podman-docker`, `containerd`, `runc` o el paquete Snap `docker`). Que
`docker` no esté instalado todavía en este punto es **normal** (lo instalará `bootstrap-servers`).

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** usuario estándar · **Impacto:** solo
> lectura (genera informe `local-*` en `evidencias/2026.1/` sin sobrescribir).

```bash
# 🟦 PROPUESTO — preflight previo (solo lectura)
chmod +x ./scripts/03-preflight-kolla.sh
./scripts/03-preflight-kolla.sh --phase pre --node lab-aio
```

### 7.5.2 Preflight posterior a `bootstrap-servers` y previo a `prechecks` y `deploy` (`--phase post`)

Tras ejecutar el Paso 8.1 (`bootstrap-servers`), comprueba **`dbus`** de nuevo, la versión de
Docker (`docker --version`), que `docker.service` esté `enabled` y `active`, el resumen de
`docker info` (versión, *cgroup driver* y *storage driver*) y ejecuta un **contenedor de prueba
mínimo** compatible con la configuración `"bridge": "none"` de Kolla:

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** `sudo` (para `docker info` y
> `docker run`) · **Nota:** el script `03-preflight-kolla.sh` es estrictamente de solo lectura y no
> lanza contenedores; la prueba de contenedor mínimo se ejecuta justo después de forma explícita.

```bash
# 🟦 PROPUESTO — 1) preflight posterior de solo lectura (genera informe local-*)
sudo ./scripts/03-preflight-kolla.sh --phase post --node lab-aio

# 🟦 PROPUESTO — 2) prueba activa de contenedor mínimo compatible con "bridge": "none" de Kolla
sudo docker run --rm --network none hello-world
```

### Regla de parada obligatoria

> ⛔ **Si cualquiera de las comprobaciones de `dbus` o `docker` falla (en `--phase pre` o en
> `--phase post`), DETÉN el procedimiento y NO ejecutes `prechecks` ni `deploy`** hasta resolver la
> causa raíz y repetir el preflight con éxito.
>
> **Regla sobre `dbus`:** **nunca reinicies `dbus.service` en caliente** (`systemctl restart dbus`
> desconecta servicios de `systemd` y sesiones activas y no es una operación segura en vivo). Ante
> un fallo de `dbus`, recoge los registros (`journalctl -u dbus -b`) y, tras corregir la causa,
> realiza un reinicio limpio de la VM (`sudo reboot`).

### Tabla de diagnóstico del preflight `dbus` y `docker`

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| `systemctl is-active dbus` no es `active` o `busctl` falla con `Failed to connect to bus` | `dbus` no instalado, dañado o socket del bus del sistema caído | `dpkg-query -W dbus`, `systemctl status dbus --no-pager`, `journalctl -u dbus -b` | Instala `dbus` si faltaba; revisa el error exacto en `journalctl`. **No reinicies `dbus` en caliente**: aplica un reinicio controlado de la VM (`sudo reboot`) tras corregir la causa |
| En `--phase pre` aparecen instalados `docker.io`, `containerd`, `runc`, `podman-docker` o snap `docker` | Paquetes heredados de Ubuntu o Snap que colisionan con `docker-ce` y `containerd.io` de `download.docker.com` | `dpkg-query -W ...` y `snap list` en la salida de `--phase pre` | **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de retirar paquetes conflictivos (`sudo apt remove …` / `sudo snap remove docker`) y vuelve a ejecutar `--phase pre` antes de `bootstrap-servers` |
| `bootstrap-servers` falla al configurar `download.docker.com` o descargar `/etc/apt/keyrings/docker.asc` | Sin salida a Internet/DNS, hora desincronizada (`chrony`) que rompe TLS o repositorio APT previo corrupto | `curl -fsSI https://download.docker.com/linux/ubuntu/gpg`, `chronyc tracking`, `ls -la /etc/apt/sources.list.d/` | Corrige DNS/NAT o sincronización horaria, limpia archivos `.list`/`.sources` rotos y repite `bootstrap-servers` |
| Tras `bootstrap-servers`, `docker.service` queda `masked`, `failed` o `inactive` | Fallo intermedio durante `install.yml` (que enmascara `docker.service` temporalmente) o sintaxis inválida en `/etc/docker/daemon.json` | `systemctl status docker --no-pager`, `ls -l /etc/systemd/system/docker.service`, `journalctl -u docker -b`, `python3 -m json.tool /etc/docker/daemon.json` | Corrige el error de `daemon.json`, desenmascara si procediera (`sudo systemctl unmask docker`) y re-ejecuta `bootstrap-servers` |
| `docker info` falla con `permission denied` o muestra *storage driver* `vfs` | Usuario fuera del grupo `docker` o módulo `overlay` ausente en el kernel | `sudo docker info --format '{{.Driver}} / {{.CgroupDriver}}'` y `cat /etc/docker/daemon.json` | Ejecuta con `sudo`; en Ubuntu 24.04 con Docker 29+ son válidos tanto `overlayfs` (*snapshotter* `containerd`, soportado por `ansible-collection-kolla` 9.x) como `overlay2` con `systemd` |
| `docker run --rm hello-world` falla con `network bridge not found` o error de red | `bootstrap-servers` fija `"bridge": "none"` e `"iptables": false` en `/etc/docker/daemon.json` | `cat /etc/docker/daemon.json` y `sudo docker network ls` | Ejecuta la prueba mínima con **`--network none`** (`sudo docker run --rm --network none hello-world`) o `--network host` |

---

## Paso 8 · Ciclo de despliegue con Kolla-Ansible 2026.1

Subcomandos contrastados en la [guía rápida 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html),
[operación 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/operating-kolla.html) y el
código fuente de `kolla_ansible/ansible.py`, `cli/commands.py`, `utils.py` y
`ansible/roles/prechecks/tasks/registry_checks.yml` (`stable/2026.1`, verificados el 2026-12-26).

### Elevación de privilegios (`sudo`) y sintaxis de la nueva CLI Python en 2026.1

En **Kolla-Ansible 2026.1**, el antiguo script Bash `tools/kolla-ansible` fue sustituido por una
CLI en Python (`cliff`). Esto introduce **tres cambios exactos** respecto a 2024.1:

1. **Orden de argumentos:** el subcomando va **antes** de `-i`:
   `kolla-ansible <subcomando> -i ~/all-in-one`.
2. **Petición interactiva de contraseña `sudo` (`ANSIBLE_BECOME_ASK_PASS=true`):** la nueva CLI
   Python **no** acepta `-K` / `--ask-become-pass` ni lee la antigua variable `EXTRA_OPTS`. Como
   `kolla-ansible` ejecuta `ansible-playbook` heredando el entorno y la terminal, en
   `ansible-core` 2.19/2.20 la petición interactiva de `sudo` se activa con la variable oficial de
   Ansible **`ANSIBLE_BECOME_ASK_PASS=true`**:

   ```bash
   # 🟦 PROPUESTO — pide la contraseña de sudo de forma interactiva (BECOME password:)
   ANSIBLE_BECOME_ASK_PASS=true kolla-ansible <subcomando> -i ~/all-in-one
   ```

   *(Si prefieres no repetir el prefijo durante la sesión, ejecuta
   `export ANSIBLE_BECOME_ASK_PASS=true` al empezar y `unset ANSIBLE_BECOME_ASK_PASS` al terminar,
   o configura `become_ask_pass = True` bajo `[privilege_escalation]` en `ansible.cfg`.)*
3. **Salvaguarda `--use-test-images` en `prechecks`:** `registry_checks.yml` detiene `prechecks`
   cuando detecta `quay.io/openstack.kolla` salvo que pases explícitamente **`--use-test-images`**.

- **Prohibido:** **nunca** pases `-e ansible_become_pass=<contraseña>` en la línea de comandos
  (queda expuesta en `~/.bash_history`, en la consola y en `ps aux`).
- **Alternativa opcional — `sudo` sin contraseña (`sudoers`, SOLO LABORATORIO):**
  - **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de crear el archivo.
  - **Riesgo:** cualquier proceso o script ejecutado bajo tu usuario puede elevar privilegios a
    `root` sin pedir contraseña; **inaceptable en producción o equipos compartidos**.
  - **Configuración (solo si la autorizas):** crea `/etc/sudoers.d/90-kolla-lab` con
    `sudo visudo -f /etc/sudoers.d/90-kolla-lab` añadiendo una única línea:
    `<usuario> ALL=(ALL) NOPASSWD: ALL`.
  - **Reversión obligatoria al terminar las prácticas:** `sudo rm -f /etc/sudoers.d/90-kolla-lab` y
    comprueba con `sudo -k && sudo -n true` (debe fallar pidiendo contraseña).

> **Se ejecuta en:** VM Linux (`lab-aio`, `venv-kolla` activo), excepto el punto de control que se
> toma en el **host Windows** con la VM apagada.

### 8.1 Preparar dependencias del host (`bootstrap-servers`)

Asegúrate de haber completado antes el **Paso 7.5.1 (`--phase pre`)**:

```bash
# 🟦 PROPUESTO — elevación interactiva de sudo mediante ANSIBLE_BECOME_ASK_PASS
source ~/venv-kolla/bin/activate
ANSIBLE_BECOME_ASK_PASS=true kolla-ansible bootstrap-servers -i ~/all-in-one
```

Al terminar `bootstrap-servers`, **ejecuta obligatoriamente el Paso 7.5.2 (`--phase post` +
contenedor mínimo)** antes de continuar con el Paso 8.2.

### 8.2 Prechecks (`--use-test-images`), descarga de imágenes (`pull`) y punto de control

```bash
# 🟦 PROPUESTO — en la VM Linux (con Paso 7.5 superado)
source ~/venv-kolla/bin/activate
ANSIBLE_BECOME_ASK_PASS=true kolla-ansible prechecks -i ~/all-in-one --use-test-images
ANSIBLE_BECOME_ASK_PASS=true kolla-ansible pull -i ~/all-in-one
```

**Punto de retorno recomendado antes de `deploy`:**

1. Apaga limpiamente la VM (`sudo poweroff`).
2. **⛔ PIDE CONFIRMACIÓN AL AUTOR** en el **host Windows** (PowerShell administrador) para crear
   un punto de control con la VM apagada:
   `Checkpoint-VM -Name "<nombre-vm-en-hyperv>" -SnapshotName "antes-de-deploy"`
   *(⚠️ validar en E2a su compatibilidad real con `ExposeVirtualizationExtensions` activo)*.
3. Vuelve a arrancar la VM (`Start-VM -Name "<nombre-vm-en-hyperv>"`).

### 8.3 Despliegue (`deploy`) y generación de credenciales (`post-deploy`)

```bash
# 🟦 PROPUESTO — en la VM Linux (venv-kolla activo)
source ~/venv-kolla/bin/activate
ANSIBLE_BECOME_ASK_PASS=true kolla-ansible deploy -i ~/all-in-one
ANSIBLE_BECOME_ASK_PASS=true kolla-ansible post-deploy -i ~/all-in-one
```

`post-deploy` genera `/etc/kolla/clouds.yaml` (método principal recomendado en la guía rápida
2026.1) y `/etc/kolla/admin-openrc.sh`. Para usar `clouds.yaml` sin copiar credenciales al
repositorio:

```bash
# 🟦 PROPUESTO — preparar acceso CLI con clouds.yaml (alternativa: source /etc/kolla/admin-openrc.sh)
mkdir -p ~/.config/openstack
cp /etc/kolla/clouds.yaml ~/.config/openstack/clouds.yaml
chmod 600 ~/.config/openstack/clouds.yaml
export OS_CLOUD=kolla-admin
```

**Nunca** versiones `/etc/kolla/clouds.yaml`, `~/.config/openstack/clouds.yaml` ni
`/etc/kolla/admin-openrc.sh` en Git.

---

## Paso 9 · Verificación de servicios y seguridad de exposición

> **Se ejecuta en:** VM Linux (`lab-aio`, `venv-kolla` activo) · **Evidencia esperada:**
> `evidencias/2026.1/<AAAA-MM-DD>_m2-2-paso9_verificacion-servicios_lab-aio.md`.

```bash
# 🟦 PROPUESTO — verificación de los servicios desplegados en 2026.1
export OS_CLOUD=kolla-admin   # o bien: source /etc/kolla/admin-openrc.sh

# En evidencias públicas, evita volcar el campo `id` del token (X-Auth-Token):
openstack token issue -c expires -c project_id -c user_id
openstack endpoint list
openstack service list
openstack compute service list
openstack network agent list          # debe mostrar agentes OVS, L3, DHCP y metadata
openstack image list
openstack volume service list

# Comprobar contenedores críticos de 2026.1 (libvirt, ProxySQL, MariaDB, Cinder LVM, kolla_toolbox)
sudo docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}' \
    | grep -E 'NAMES|nova_libvirt|proxysql|mariadb|kolla_toolbox|cinder_volume|tgtd|iscsid|horizon'
sudo docker exec nova_libvirt virsh list --all

# Comprobar Horizon y en qué interfaces escuchan los puertos (seguridad del laboratorio)
curl -I http://172.16.10.250/
sudo ss -tulpn | grep -E ':80|:5000|:8774|:9292|:9696|:8776'
```

**Comprobación de exposición:** verifica que los puertos de Horizon y las API escuchan únicamente en
la red interna privada `172.16.10.0/24` (NAT interno de Hyper-V sin reenvío de puertos desde tu red
doméstica ni desde Internet) y que `ip -br addr` en la VM no tiene ninguna IP pública.

---

## Paso 10 · Primera nube funcional (extremo a extremo)

Ejecuta esta secuencia completa (detallada como práctica en
[labs/m2-entorno/m2-2-01-aio-completo](../../labs/m2-entorno/m2-2-01-aio-completo/README.md)) para
cubrir todos los criterios de aceptación de E2a:

> **Se ejecuta en:** VM Linux (`lab-aio`, `venv-kolla` activo y credenciales cargadas), y prueba SSH
> final desde el **host Windows**.

```bash
# 🟦 PROPUESTO
export OS_CLOUD=kolla-admin   # o bien: source /etc/kolla/admin-openrc.sh

# 1. Keystone: proyecto y usuario con rol limitado (member)
openstack project create lab-proyecto
openstack user create --project lab-proyecto --password-prompt lab-usuario
openstack role add --project lab-proyecto --user lab-usuario member
openstack role assignment list --project lab-proyecto --names

# 2. Glance: subir imagen CirrOS
curl -fsSLO https://download.cirros-cloud.net/0.6.2/cirros-0.6.2-x86_64-disk.img
openstack image create "cirros-0.6.2" \
    --file cirros-0.6.2-x86_64-disk.img \
    --disk-format qcow2 --container-format bare --public
openstack image list

# 3. Neutron: red externa plana (physnet1), red privada y router
openstack network create --external --provider-physical-network physnet1 \
    --provider-network-type flat ext-net
openstack subnet create --network ext-net --no-dhcp \
    --allocation-pool start=172.16.30.100,end=172.16.30.200 \
    --gateway 172.16.30.1 --subnet-range 172.16.30.0/24 ext-subnet

openstack network create priv-net
openstack subnet create --network priv-net --subnet-range 10.0.10.0/24 priv-subnet
openstack router create lab-router
openstack router set --external-gateway ext-net lab-router
openstack router add subnet lab-router priv-subnet

# 4. Nova + Neutron: flavor, clave SSH, grupo de seguridad, instancia e IP flotante
openstack flavor create --ram 512 --disk 1 --vcpus 1 m1.tiny
ssh-keygen -t ed25519 -f ~/.ssh/id_lab_cirros -N ""
openstack keypair create --public-key ~/.ssh/id_lab_cirros.pub lab-key

openstack security group rule create --proto icmp default
openstack security group rule create --proto tcp --dst-port 22 default

openstack server create --flavor m1.tiny --image cirros-0.6.2 \
    --network priv-net --key-name lab-key --security-group default vm-prueba
openstack floating ip create ext-net
openstack server add floating ip vm-prueba <FLOATING_IP>

# 5. Cinder: crear volumen, adjuntarlo a la instancia y montarlo dentro (por SSH)
openstack volume create --size 1 vol-prueba
openstack server add volume vm-prueba vol-prueba
# Dentro de la instancia (cirros@<FLOATING_IP>): lsblk, sudo mkfs.ext4 /dev/vdb, sudo mount /dev/vdb /mnt
```

**Comprobación SSH desde el host Windows:** copia la clave privada de prueba a tu usuario local en
Windows (sin versionarla jamás en Git) y ejecuta en PowerShell:

```powershell
# 🟦 PROPUESTO — en el host Windows (alcanza 172.16.30.x por la vNIC de lab-provider)
ping 172.16.30.<X>
ssh -i <ruta-clave-privada> cirros@172.16.30.<X>
```

---

## Paso 11 · Limpieza y reversión

> **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de ejecutar cualquiera de las dos opciones: ambas son
> destructivas y eliminan todos los recursos desplegados de OpenStack.

- **Opción A — Destruir contenedores y volúmenes de Kolla (VM Linux):**

  ```bash
  # 🟦 PROPUESTO — ⛔ PIDE CONFIRMACIÓN AL AUTOR
  source ~/venv-kolla/bin/activate
  ANSIBLE_BECOME_ASK_PASS=true kolla-ansible destroy -i ~/all-in-one --yes-i-really-really-mean-it
  ```

- **Opción B — Restaurar el punto de control en Hyper-V (host Windows, VM apagada):**

  ```powershell
  # 🟦 PROPUESTO — ⛔ PIDE CONFIRMACIÓN AL AUTOR
  Restore-VMSnapshot -VMName "<nombre-vm-en-hyperv>" -Name "antes-de-deploy"
  ```

---

## Diagnóstico rápido de incidencias frecuentes (E2a)

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| `ping 172.16.10.1` da 100 % de pérdida, pero hay salida a Internet | Cortafuegos de Windows bloqueando ICMP Echo Request entrante en `vEthernet (lab-mgmt)` | `ping -c 3 1.1.1.1` y `ping -c 3 archive.ubuntu.com` en la VM; opcional en Windows: `Get-NetFirewallProfile` y reglas `*Echo*` | No bloquea el Paso 1 si hay salida por IP y por nombre; no es necesario abrir ICMP en el host |
| `kolla-ansible` falla con `Missing sudo password` o `unrecognized arguments` | En 2026.1 el subcomando va antes de `-i` y la CLI Python no acepta `-K` ni `EXTRA_OPTS` | `kolla-ansible --help` y `kolla-ansible bootstrap-servers --help` | Ejecutar `ANSIBLE_BECOME_ASK_PASS=true kolla-ansible <subcomando> -i ~/all-in-one` |
| `prechecks` falla con `Kolla images from quay.io/openstack.kolla namespace are meant only for testing purposes` | Salvaguarda de `registry_checks.yml` en Kolla-Ansible 2026.1 | Revisar el mensaje exacto de la tarea `Check if using quay.io/openstack.kolla images` | Añadir **`--use-test-images`** al comando `prechecks`: `ANSIBLE_BECOME_ASK_PASS=true kolla-ansible prechecks -i ~/all-in-one --use-test-images` |
| `cinder_backup` falla al iniciar o busca `/etc/ceph/ceph.conf` | En 2026.1 `enable_cinder_backup` es `true` por defecto con `cinder_backup_driver: "ceph"` | `grep -E 'cinder' /etc/kolla/globals.yml` y `sudo docker logs cinder_backup` | Fijar `enable_cinder_backup: false` en `/etc/kolla/globals.yml` y ejecutar `reconfigure` o `deploy` |
| `prechecks` falla en la VIP | `kolla_internal_vip_address` ocupada (o igual a `<IP_VM>` con `enable_haproxy: true`) | `ip addr` y `ping 172.16.10.250` | Elegir una IP libre en la subred de gestión distinta de `<IP_VM>` |
| Instancias no alcanzan la red externa | `neutron_external_interface` tiene IP asignada | `ip -br addr` en NIC2 | Retirar la IP de NIC2 y dejarla activa para `br-ex` |
| `cinder-volume` falla al iniciar | No existe el VG `cinder-volumes` | `sudo vgs` | Crear PV y VG en el disco de Cinder (Paso 5) |
| Instancia en `ERROR` | Falta `/dev/kvm` o `nova_compute_virt_type` incorrecto | `kvm-ok` y `sudo docker logs nova_compute` | Completar y verificar [Lab M2-1-01](../../labs/m2-entorno/m2-1-01-verificacion-kvm-anidado/README.md) |
| SSH por IP flotante no responde desde Windows | Falta regla TCP 22 en grupo de seguridad o vNIC de Windows en `lab-provider` | `openstack security group rule list default`; `Get-NetIPAddress` | Añadir regla TCP 22 y verificar `172.16.30.1/24` en `vEthernet (lab-provider)` |

*(Para incidencias específicas de `dbus` y `docker`, consulta la tabla dedicada en el [Paso 7.5](#tabla-de-diagnóstico-del-preflight-dbus-y-docker).)*

---

## Criterios de aceptación y seguridad de la fase E2a

La fase **E2a** solo se considera completada cuando existan evidencias reales (fecha ISO, nodo,
comando y salida real sin editar, sin secretos, sin datos personales ni modelo del equipo) en
[evidencias/2026.1/](../../evidencias/2026.1/README.md) para **los seis puntos siguientes**:

1. `/dev/kvm` presente (`kvm_intel` o `kvm_amd` según el host) y arranque de dominio QEMU con
   aceleración `-accel kvm` verificada (`info kvm` → `kvm support: enabled`, no TCG).
2. Todos los servicios desplegados activos (`Keystone`, `Nova/Placement`, `Neutron`, `Glance`,
   `Cinder`, `Horizon`, `MariaDB + ProxySQL`, `HAProxy + Keepalived`) y endpoints en el catálogo.
3. Una instancia accesible por SSH mediante IP flotante desde el host Windows.
4. Un volumen de Cinder creado, adjuntado y montado dentro de la instancia.
5. Una imagen subida a Glance.
6. Un proyecto y un usuario con rol limitado (`member`) creados en Keystone.

*(Nota: **Swift** dejó de ser desplegable con Kolla-Ansible en la serie `2025.1` y no forma parte de
los criterios de E2a; consulta su tratamiento en [M10 · Object Storage (Swift)](../coa/m10-object-storage-swift.md).)*

> **Revisión obligatoria antes de publicar evidencias:** elimina o enmascara contraseñas, tokens,
> claves privadas, correos personales, modelos exactos de equipo/CPU y direcciones IP públicas.

---

## Referencias

- [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261)
- [Kolla-Ansible 2026.1 — quickstart](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html)
- [Kolla-Ansible 2026.1 — HAProxy guide](https://docs.openstack.org/kolla-ansible/2026.1/reference/high-availability/haproxy-guide.html)
- [Kolla-Ansible 2026.1 — operating Kolla](https://docs.openstack.org/kolla-ansible/2026.1/user/operating-kolla.html)
- [Kolla-Ansible 2026.1 — Cinder guide](https://docs.openstack.org/kolla-ansible/2026.1/reference/storage/cinder-guide.html)
- [Kolla-Ansible 2026.1 — Neutron guide](https://docs.openstack.org/kolla-ansible/2026.1/reference/networking/neutron.html)
- [Kolla-Ansible 2026.1 — notas de versión](https://docs.openstack.org/releasenotes/kolla-ansible/2026.1.html)
- [QEMU — Invocation](https://www.qemu.org/docs/master/system/invocation.html) y [QEMU Monitor](https://www.qemu.org/docs/master/system/monitor.html)

---

**Anterior:** [M2-1 · Host Hyper-V](m2-1-host-hyperv.md) ·
**Laboratorio asociado:** [Lab M2-2-01 · AIO completo](../../labs/m2-entorno/m2-2-01-aio-completo/README.md) ·
**Siguiente:** [M2-3 · Multinodo sobre Hyper-V](m2-3-multinodo-hyperv.md)
