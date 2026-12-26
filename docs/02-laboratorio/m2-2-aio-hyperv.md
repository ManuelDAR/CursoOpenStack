# M2-2 · OpenStack todo en uno sobre Hyper-V (Perfil A · Fase E2a)

> 🟨 **Estado: ejecución en curso (Pasos 1–7 parcialmente archivados; Paso 7.5 y Pasos 8–10
> propuestos).** Guía paso a paso para desplegar **OpenStack 2024.1 Caracal** en modalidad **todo
> en uno (*all-in-one*)** sobre la máquina virtual preparada en
> [M2-1 · Host Hyper-V](m2-1-host-hyperv.md), incluyendo **Keystone, Nova, Neutron (ML2/OVS),
> Glance, Cinder (LVM), Swift (XFS + anillos, 3 discos / 3 réplicas) y Horizon**. Los pasos no
> ejecutados permanecen como 🟦 Propuesto hasta archivar sus evidencias reales en
> [evidencias/m2/](../../evidencias/m2/README.md).

> ⚠️ **Aviso de seguridad obligatorio (Caracal *Unmaintained*).** OpenStack **2024.1 Caracal** está
> en estado *Unmaintained* y **no recibe parches oficiales de seguridad**. Este despliegue sirve
> únicamente como laboratorio aislado de estudio: **nunca expongas Horizon ni las API a Internet**,
> no reutilices contraseñas reales y no almacenes datos sensibles ni personales.

> **Referencia central y neutralidad de hardware:** consulta versiones, fuentes y perfiles en
> [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-caracal-20241).
> El host de laboratorio puede ser **Intel** o **AMD** y cambiar entre ejecuciones: ninguna
> comprobación exige un fabricante concreto ni el modelo del equipo. Los pasos destructivos llevan
> la marca **⛔ PIDE CONFIRMACIÓN AL AUTOR**.

---

## Paso 1 · Instalación del sistema operativo y comprobación de red

Instala un sistema operativo Linux soportado por Kolla-Ansible 2024.1 en la VM creada en M2-1:
**Ubuntu 22.04 LTS (Jammy)** o **Ubuntu 24.04 LTS (Noble)**. Existen **dos variantes de
instalación** válidas; el archivo de Netplan y el comportamiento en el arranque cambian según cuál
elijas:

| Variante | Cómo se aprovisiona | Archivo de Netplan típico | Detalle operativo importante |
|---|---|---|---|
| **A · Instalador Ubuntu Server (ISO)** | Instalación interactiva paso a paso | `/etc/netplan/00-installer-config.yaml` | La configuración estática queda persistida directamente por Subiquity |
| **B · Imagen cloud (*cloud image* + `seed.iso` / `cloud-init`)** | Disco base cloud (`cloudimg-rootfs`) + ISO `CIDATA` | `/etc/netplan/50-cloud-init.yaml` | `cloud-init` genera el YAML de red a partir del `network-config` del `seed.iso`. Si editas Netplan manualmente, conviene crear `/etc/cloud/cloud.cfg.d/99-disable-network-config.cfg` (`network: {config: disabled}`) o definir la IP fija en `seed.iso` para evitar reversiones en reinicios *(en el entorno actual, el autor observó que la red no se revirtió tras varios reinicios; ver evidencias retroactivas en [`evidencias/m2/README.md`](../../evidencias/m2/README.md#evidencias-retroactivas-capturadas-después-de-ejecutar-los-pasos-17))* |

Asigna a **NIC1** (`lab-mgmt`) una IP estática parametrizada **`<IP_VM>/24`** (en el entorno
actual: **`172.16.10.2/24`**, puerta de enlace `172.16.10.1`, DNS válido) y deja **NIC2**
(`lab-provider`) **activa (`UP`) y sin dirección IPv4**.

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** usuario estándar (`sudo` para aplicar
> Netplan) · **Reversión:** restaurar el archivo YAML anterior en `/etc/netplan/` y ejecutar
> `sudo netplan apply`.

```bash
# 🟨 EJECUTADO — verificación de SO, red, conectividad y discos (solo lectura)
lsb_release -a
ip -br addr           # NIC1 con <IP_VM>/24 (p. ej. 172.16.10.2/24); NIC2 UP SIN IPv4
ip route              # default via 172.16.10.1
ping -c 3 172.16.10.1 # Informativo: 100 % pérdida NO bloquea el paso si hay salida a Internet
ping -c 3 1.1.1.1     # Comprobación de enrutamiento y NAT por IP (sin depender de DNS)
ping -c 3 archive.ubuntu.com  # Comprobación de resolución DNS + salida a Internet por nombre
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINT
```

> **Sobre el `ping` a la puerta de enlace (`172.16.10.1`):** una pérdida del 100 % hacia
> `172.16.10.1` **no bloquea el Paso 1** siempre que funcionen las comprobaciones de salida a
> Internet por IP (`1.1.1.1`) y por nombre (`archive.ubuntu.com` / `google.com`). La causa más
> probable (⚠️ no confirmada en el host) es que el cortafuegos de Windows bloquea ICMP Echo Request
> entrante en `vEthernet (lab-mgmt)` mientras permite el tráfico NAT saliente (ver fila en
> [Diagnóstico rápido](#diagnóstico-rápido-de-incidencias-frecuentes-e2a)).
>
> **Evidencia archivada:**
> [`2026-12-23_m2-2-paso1_so-red-discos_lab-aio.md`](../../evidencias/m2/2026-12-23_m2-2-paso1_so-red-discos_lab-aio.md).

---

## Paso 2 · Usuario no root, SSH por clave, nombre de host y NTP

> **Se ejecuta en:** VM Linux (`lab-aio`, y generación de clave en host Windows) · **Privilegios:**
> `sudo` en la VM · **Reversión:** revertir `/etc/hosts`, `/etc/ssh/sshd_config.d/` o `chrony.conf`.

1. Crea o utiliza un usuario estándar con permisos `sudo` (no operes como `root`).
2. Copia tu clave pública SSH desde el host Windows (`ssh-copy-id` o `~/.ssh/authorized_keys`),
   comprueba que entras por clave y desactiva la autenticación por contraseña en SSH
   (`/etc/ssh/sshd_config.d/99-lab-hardening.conf`: `PasswordAuthentication no`).
3. Asegura coherencia entre `hostname` y `/etc/hosts` usando la IP real **`<IP_VM>`** (en el
   entorno actual: `172.16.10.2`):

```bash
# 🟨 EJECUTADO — en la VM Linux (sustituye <IP_VM> por la IP real de NIC1, p. ej. 172.16.10.2)
sudo hostnamectl set-hostname lab-aio
# Añade en /etc/hosts (evitando duplicados): <IP_VM> lab-aio
grep -E 'lab-aio' /etc/hosts
```

4. Instala y comprueba **`chrony`** (tras desactivar *Time Synchronization* / *Sincronización de
   hora* en Hyper-V en M2-1 §A.6):

```bash
# 🟨 EJECUTADO — en la VM Linux
sudo apt update && sudo apt install -y chrony
sudo systemctl enable --now chrony
chronyc tracking
chronyc sources -v
```

> **Evidencia archivada:**
> [`2026-12-23_m2-2-paso2_hostname-hosts-ntp_lab-aio.md`](../../evidencias/m2/2026-12-23_m2-2-paso2_hostname-hosts-ntp_lab-aio.md)
> *(el `Skew: 1000000.000 ppm` recién arrancado `chrony` es normal; archiva la segunda captura
> estable de `chronyc tracking`, el endurecimiento `sshd -T` y el estado post-reinicio siguiendo
> las [evidencias retroactivas](../../evidencias/m2/README.md#evidencias-retroactivas-capturadas-después-de-ejecutar-los-pasos-17))*.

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
   - **Evidencia archivada:**
     [`2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`](../../evidencias/m2/2026-12-23_m2-1-01_kvm-anidado_lab-aio.md).
2. **Prueba activa de arranque QEMU con KVM forzado (pendiente):**
   - Integridad de CirrOS 0.6.2 verificada contra `MD5SUMS`, arranque con
     `qemu-system-x86_64 -accel kvm` (sin retroceso a TCG), tiempo hasta `cirros login:`
     registrado, `info kvm` → `kvm support: enabled` e `info accelerators` → `[kvm]` en el monitor
     de QEMU, y apagado limpio.
   - **Evidencia esperada:** `evidencias/m2/<AAAA-MM-DD>_m2-1-01_arranque-qemu-kvm_lab-aio.md`.

---

## Paso 4 · Entorno virtual, Ansible y Kolla-Ansible (`unmaintained/2024.1`)

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** `sudo` para paquetes `apt`, usuario
> estándar para el `venv` · **Reversión:** borrar `~/venv-kolla`.

> **Verificación de `upper-constraints` (comprobada con `curl -I` / `-IL` el 2026-12-24):**
> `https://releases.openstack.org/constraints/upper/2024.1` devuelve **`HTTP/1.1 301 Moved Permanently`**
> hacia **`https://opendev.org/openstack/requirements/raw/branch/unmaintained/2024.1/upper-constraints.txt`**,
> que responde **`HTTP/1.1 200 OK`** (`text/plain; charset=utf-8`). Si algún cliente no siguiera la
> redirección `301`, usa directamente la URL destino de `opendev.org`.

```bash
# 🟨 EJECUTADO — dependencias del controlador en la VM
sudo apt update
sudo apt install -y git python3-dev libffi-dev gcc libssl-dev python3-venv lvm2 parted xfsprogs

python3 -m venv ~/venv-kolla
source ~/venv-kolla/bin/activate
pip install -U pip

# Rango verificado en notas de versión 2024.1: ansible-core>=2.15,<2.16.99
# (en Ubuntu 24.04 con Python 3.12, usa '>=2.16,<2.16.99')
pip install 'ansible-core>=2.16,<2.16.99'

# Kolla-Ansible 2024.1 desde la rama remota verificada unmaintained/2024.1
# (alternativa PyPI: pip install 'kolla-ansible>=18.0.0,<19.0.0')
pip install git+https://opendev.org/openstack/kolla-ansible@unmaintained/2024.1

# Cliente OpenStack alineado con Caracal mediante upper-constraints oficiales
# (alternativa directa si falla la redirección 301:
#  https://opendev.org/openstack/requirements/raw/branch/unmaintained/2024.1/upper-constraints.txt)
pip install python-openstackclient -c https://releases.openstack.org/constraints/upper/2024.1

# Instalar dependencias de colecciones de Ansible y copiar plantillas base
kolla-ansible install-deps
sudo mkdir -p /etc/kolla
sudo chown "$USER:$USER" /etc/kolla
cp -r ~/venv-kolla/share/kolla-ansible/etc_examples/kolla/* /etc/kolla/
cp ~/venv-kolla/share/kolla-ansible/ansible/inventory/all-in-one ~/all-in-one

kolla-ansible --version
ansible --version
openstack --version
```

> **Evidencia archivada:**
> [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../../evidencias/m2/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md)
> (`kolla-ansible 18.8.1`, `ansible [core 2.16.20]`, `Python 3.12.3`, `openstack 6.6.1`).

---

## Paso 5 · Preparación de discos (Cinder LVM y Swift XFS)

> **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de ejecutar `pvcreate`, `vgcreate`, `parted` o `mkfs.xfs`.
> Comprueba primero con `lsblk` qué dispositivo (`/dev/sdX`) corresponde exactamente al disco de
> Cinder y cuáles a los discos de Swift para **no borrar jamás el disco del sistema operativo**.

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** `sudo` · **Reversión:** para Cinder,
> `sudo vgremove cinder-volumes && sudo pvremove /dev/sdX`; para Swift, `sudo wipefs -a /dev/sdY1`
> y `sudo wipefs -a /dev/sdY`.

### 5.1 Disco de Cinder (grupo de volúmenes LVM `cinder-volumes`)

```bash
# 🟨 EJECUTADO — ⛔ PIDE CONFIRMACIÓN AL AUTOR (sustituir /dev/sdb por el disco Cinder real)
lsblk
sudo pvcreate /dev/sdb
sudo vgcreate cinder-volumes /dev/sdb
sudo vgs
```

### 5.2 Discos de Swift (tabla GPT `KOLLA_SWIFT_DATA` y formato XFS — NO LVM)

Procedimiento contrastado en la [guía de Swift de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/swift-guide.html)
(consultada el 2026-12-22), aplicando la decisión adoptada en
[Requisitos y versiones §1](../00-requisitos-y-versiones.md#opciones-de-dispositivos-y-réplicas-para-swift-en-un-solo-nodo-de-almacenamiento)
(**3 discos dedicados y 3 réplicas**, p. ej. `sdc sdd sde` → etiquetas `d0`, `d1`, `d2`):

```bash
# 🟨 EJECUTADO — ⛔ PIDE CONFIRMACIÓN AL AUTOR (verificar letras exactas con lsblk)
index=0
for d in sdc sdd sde; do
    sudo parted "/dev/${d}" -s -- mklabel gpt mkpart KOLLA_SWIFT_DATA 1 -1
    sudo mkfs.xfs -f -L "d${index}" "/dev/${d}1"
    (( index++ ))
done

# Comprobación de etiquetas GPT y XFS
lsblk -o NAME,SIZE,PARTLABEL,FSTYPE,LABEL
```

> **Evidencia archivada:**
> [`2026-12-23_m2-2-pasos5-7_discos-globals-passwords_lab-aio.md`](../../evidencias/m2/2026-12-23_m2-2-pasos5-7_discos-globals-passwords_lab-aio.md).
> *(Los anillos de Swift se generan tras `bootstrap-servers` y el Paso 7.5, en el Paso 8.2.)*

---

## Paso 6 · Comprobación de registros y configuración de `/etc/kolla/globals.yml`

> ⚠️ **Pendiente de evidencia en la VM (`<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`).**
> La guía rápida de Kolla-Ansible 2024.1 apunta por defecto a **`quay.io/openstack.kolla`**, pero
> Caracal está en estado *Unmaintained*. **No des por supuesta** la ausencia o presencia de
> etiquetas `2024.1-*` sin ejecutar antes la comprobación reproducible siguiente desde tu propia VM
> y archivar la salida en `evidencias/m2/`.

### 6.1 Prueba reproducible de disponibilidad en ambos registros (solo lectura)

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** usuario estándar · **Evidencia:**
> `evidencias/m2/<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`.

```bash
# 🟦 PROPUESTO — comprobar etiquetas 2024.1-* en AMBOS registros antes de fijar globals.yml
for img in keystone swift-base; do
    echo "=== quay.io/openstack.kolla/${img} (etiquetas 2024.1*) ==="
    curl -fsSL "https://quay.io/api/v1/repository/openstack.kolla/${img}/tag/?filter_tag_name=like:2024.1" \
        | python3 -c "import sys,json; d=json.load(sys.stdin); print([(t['name'], t.get('last_modified','')) for t in d.get('tags',[])])"

    echo "=== docker.io/kolla/${img} (etiquetas 2024.1*) ==="
    curl -fsSL "https://hub.docker.com/v2/repositories/kolla/${img}/tags/?name=2024.1&page_size=20" \
        | python3 -c "import sys,json; d=json.load(sys.stdin); print([(t['name'], t.get('last_updated','')) for t in d.get('results',[])])"
done
```

*(Opcional, solo después de instalar Docker en el Paso 8.1: contrasta además el manifiesto OCI con
`sudo docker manifest inspect quay.io/openstack.kolla/swift-base:2024.1-ubuntu-jammy` y
`sudo docker manifest inspect docker.io/kolla/swift-base:2024.1-ubuntu-jammy`.)*

### 6.2 Decisión condicional para `docker_registry` y `docker_namespace` (⚠️ hasta archivar 6.1)

Aplica únicamente el caso que demuestre tu evidencia `<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`:

| Resultado observado en la prueba 6.1 | Valores en `/etc/kolla/globals.yml` |
|---|---|
| **Caso A:** `quay.io/openstack.kolla` devuelve etiquetas `2024.1-ubuntu-jammy` | `docker_registry: "quay.io"` y `docker_namespace: "openstack.kolla"` *(valor por defecto de Kolla-Ansible 2024.1)* |
| **Caso B:** `quay.io/openstack.kolla` devuelve lista vacía `[]`, y `docker.io/kolla` sí devuelve `2024.1-ubuntu-jammy` | `docker_registry: "docker.io"` y `docker_namespace: "kolla"` *(⚠️ confirmar con `kolla-ansible pull` en 8.3)* |
| **Caso C:** ninguno de los dos registros devuelve `2024.1-*` | Construir imágenes locales con `kolla-build` sobre la rama `unmaintained/2024.1` y publicarlas en un registro local |

### 6.3 Configuración de `/etc/kolla/globals.yml`

Usa la plantilla [config/hyperv/globals.yml.example](../../config/hyperv/globals.yml.example) como
base y sustituye los marcadores `<REGISTRO_CONFIRMADO>` y `<NAMESPACE_CONFIRMADO>` según el
resultado de 6.1 (⚠️ no decidas `docker_registry` / `docker_namespace` sin archivar esa prueba):

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Archivo:** `/etc/kolla/globals.yml` (sin contraseñas).

```yaml
---
# ── Registro e identidad (2024.1 Caracal) ────────────────
# ⚠️ Ajustar según evidencia <AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md:
#   Caso A: docker_registry: "quay.io"   / docker_namespace: "openstack.kolla"
#   Caso B: docker_registry: "docker.io" / docker_namespace: "kolla"
docker_registry: "<REGISTRO_CONFIRMADO>"
docker_namespace: "<NAMESPACE_CONFIRMADO>"
kolla_base_distro: "ubuntu"
openstack_release: "2024.1"

# ── Motor de contenedores ────────────────────────────────
kolla_container_engine: "docker"        # valor por defecto en 2024.1 (podman soportado)

# ── Red (esquema de 2 NIC) ───────────────────────────────
network_interface: "eth0"               # sustituir por nombre real de NIC1 (lab-mgmt)
neutron_external_interface: "eth1"      # sustituir por nombre real de NIC2 (lab-provider, SIN IP)
kolla_internal_vip_address: "172.16.10.250"   # IP libre en 172.16.10.0/24 (distinta de <IP_VM>)

# HAProxy y Keepalived: valores por defecto ("yes") en la guía rápida all-in-one y en la guía
# de HAProxy de Kolla-Ansible 2024.1 (docs.openstack.org/kolla-ansible/2024.1/.../haproxy-guide.html).
# Alternativa oficial si no quieres una VIP dedicada: enable_haproxy: "no" y enable_keepalived: "no"
# asignando a kolla_internal_vip_address la IP real de NIC1 (<IP_VM>).
enable_haproxy: "yes"

# ── Mecanismo de red ML2/OVS explícito ───────────────────
neutron_plugin_agent: "openvswitch"

# ── Cómputo (exige haber superado el Paso 3) ─────────────
nova_compute_virt_type: "kvm"

# ── Almacenamiento: Cinder (LVM) y Swift (XFS + anillos) ─
enable_cinder: "yes"
enable_cinder_backend_lvm: "yes"
enable_swift: "yes"

# ── Seguridad del laboratorio aislado ────────────────────
kolla_enable_tls_internal: "no"
kolla_enable_tls_external: "no"
```

---

## Paso 7 · Generación y protección de contraseñas

> **Se ejecuta en:** VM Linux (`lab-aio`, `venv-kolla` activo) · **Privilegios:** usuario propietario
> de `/etc/kolla` (`chmod 600`) · **Seguridad:** `/etc/kolla/passwords.yml` **nunca** se copia al
> repositorio, **nunca** se imprime su contenido en evidencias ni se reutilizan sus valores fuera
> del laboratorio.

```bash
# 🟨 EJECUTADO
source ~/venv-kolla/bin/activate
kolla-genpwd
chmod 600 /etc/kolla/passwords.yml
ls -l /etc/kolla/passwords.yml
```

> **Evidencia archivada:**
> [`2026-12-23_m2-2-pasos5-7_discos-globals-passwords_lab-aio.md`](../../evidencias/m2/2026-12-23_m2-2-pasos5-7_discos-globals-passwords_lab-aio.md)
> *(para capturar el contenido sin secretos de `/etc/kolla/globals.yml` y permisos de `passwords.yml`
> tras editar con `nano`, consulta las
> [evidencias retroactivas](../../evidencias/m2/README.md#evidencias-retroactivas-capturadas-después-de-ejecutar-los-pasos-17))*.

---

## Paso 7.5 · Preflight de `dbus` y `docker` (antes y después de `bootstrap-servers`)

> 🟦 **Propuesto (obligatorio antes de `bootstrap-servers` y antes de `prechecks`/`deploy`).**
> Automatizado en solo lectura por [`scripts/03-preflight-kolla.sh`](../../scripts/03-preflight-kolla.sh).
> **Evidencia esperada:** `evidencias/m2/<AAAA-MM-DD>_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md`
> (el script guarda primero con prefijo `local-` para que revises privacidad y escribas tu
> interpretación antes de renombrarlo).

### Qué instala `bootstrap-servers` para Docker en Ubuntu (verificado en `openstack.kolla` 2024.1)

Según el código de la colección `openstack.kolla` (`unmaintained/2024.1`, roles `baremetal`,
`packages` y `docker`, verificado el 2026-12-24), con `enable_docker_repo: true` (por defecto en
Ubuntu):

1. Instala `ca-certificates` y `gnupg`, descarga la clave GPG desde
   `https://download.docker.com/linux/ubuntu/gpg` en `/etc/apt/keyrings/docker.asc` y crea el
   repositorio DEB822 `/etc/apt/sources.list.d/docker.sources` apuntando a
   **`https://download.docker.com/linux/ubuntu`** (`Suites: <noble|jammy>`, `Components: stable`).
2. Enmascara temporalmente `docker.service` durante la instalación APT e instala **`docker-ce`**
   (que arrastra `docker-ce-cli` y `containerd.io`) junto con **`apparmor`**.
3. Escribe `/etc/docker/daemon.json` con **`"iptables": false`**, **`"bridge": "none"`** y
   **`"ip-forward": false`** (para que Neutron/OVS controle las reglas de red), y después
   desenmascara, habilita y arranca `docker.service` a través de `systemd` (que depende de `dbus`).
4. Retira paquetes potencialmente conflictivos de Ubuntu (`lxd`, `lxc`, `open-iscsi`) e instala el
   SDK de Python para Docker (`openstack.kolla.docker_sdk`).

### 7.5.1 Preflight previo a `bootstrap-servers` (`--phase pre`, solo lectura)

Comprueba que **`dbus`** está instalado y activo (paquete, `systemctl`, `busctl`) y que **no
existen restos conflictivos** de Docker (`docker.io`, `docker-doc`, `docker-compose`,
`docker-compose-v2`, `podman-docker`, `containerd`, `runc` o el paquete Snap `docker`). Que
`docker` no esté instalado todavía en este punto es **normal** (lo instalará `bootstrap-servers`).

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** usuario estándar · **Impacto:** solo
> lectura (genera informe `local-*` sin sobrescribir).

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
# ⚠️ Pendiente de verificar en E2a (descarga hello-world desde Docker Hub si no está en caché)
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
| `systemctl is-active dbus` no es `active` o `busctl` falla con `Failed to connect to bus` | `dbus` no instalado, dañado o sesión/socket del bus del sistema caído | `dpkg-query -W dbus`, `systemctl status dbus --no-pager`, `journalctl -u dbus -b` | Instala `dbus` si faltaba; revisa el error exacto en `journalctl`. **No reinicies `dbus` en caliente**: aplica un reinicio controlado de la VM (`sudo reboot`) tras corregir la causa |
| En `--phase pre` aparecen instalados `docker.io`, `containerd`, `runc`, `podman-docker` o snap `docker` | Paquetes heredados de Ubuntu o Snap que colisionan con `docker-ce` y `containerd.io` de `download.docker.com` | `dpkg-query -W ...` y `snap list` en la salida de `--phase pre` | **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de retirar paquetes conflictivos (`sudo apt remove …` / `sudo snap remove docker`) y vuelve a ejecutar `--phase pre` antes de `bootstrap-servers` |
| `bootstrap-servers` falla al configurar `download.docker.com` o descargar `/etc/apt/keyrings/docker.asc` | Sin salida a Internet/DNS, hora desincronizada (`chrony`) que rompe TLS o repositorio APT previo corrupto | `curl -fsSI https://download.docker.com/linux/ubuntu/gpg`, `chronyc tracking`, `ls -la /etc/apt/sources.list.d/` | Corrige DNS/NAT o sincronización horaria, limpia archivos `.list`/`.sources` rotos y repite `bootstrap-servers` |
| Tras `bootstrap-servers`, `docker.service` queda `masked`, `failed` o `inactive` | Fallo intermedio durante `install.yml` (que enmascara `docker.service` temporalmente) o sintaxis inválida en `/etc/docker/daemon.json` | `systemctl status docker --no-pager`, `ls -l /etc/systemd/system/docker.service`, `journalctl -u docker -b`, `python3 -m json.tool /etc/docker/daemon.json` | Corrige el error de `daemon.json`, desenmascara si procediera (`sudo systemctl unmask docker`) y re-ejecuta `bootstrap-servers` para restablecer el estado idempotente |
| `docker info` falla con `permission denied` o muestra *storage driver* `vfs` / *cgroup driver* inesperado (`cgroupfs` en Ubuntu 24.04) | Usuario fuera del grupo `docker`, falta `overlay` en kernel o `daemon.json` mal configurado (⚠️ pendiente de confirmar drivers reales en E2a) | `sudo docker info --format '{{.Driver}} / {{.CgroupDriver}}'` y `cat /etc/docker/daemon.json` | Ejecuta con `sudo` (no es necesario añadir usuarios sin privilegios al grupo `docker`); si `StorageDriver` no es `overlay2`, verifica soporte `overlay` en el kernel antes de continuar |
| `docker run --rm hello-world` falla con `network bridge not found` o error de red | `bootstrap-servers` fija `"bridge": "none"` e `"iptables": false` en `/etc/docker/daemon.json` (⚠️ pendiente de verificar comportamiento exacto en E2a) | `cat /etc/docker/daemon.json` y `sudo docker network ls` | Ejecuta la prueba mínima con **`--network none`** (`sudo docker run --rm --network none hello-world`) o `--network host` |

---

## Paso 8 · Ciclo de despliegue y generación de anillos de Swift

Subcomandos contrastados en la [guía rápida](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html),
[operación](https://docs.openstack.org/kolla-ansible/2024.1/user/operating-kolla.html),
[guía de Swift](https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/swift-guide.html)
y el código fuente de `tools/kolla-ansible` (`unmaintained/2024.1`, verificado el 2026-12-24).

### Elevación de privilegios (`sudo`) en `kolla-ansible` 2024.1

En Kolla-Ansible 2024.1 (`kolla-ansible --help`), el script contenedor **no acepta `-K` ni
`--ask-become-pass` directamente** (falla con error de `getopt`). En su lugar, documenta la
variable de entorno **`EXTRA_OPTS`** para pasar argumentos adicionales a `ansible-playbook`:

- **Forma recomendada (contraseña interactiva, nunca en texto plano en línea de comandos):**

  ```bash
  # 🟦 PROPUESTO — pide la contraseña de sudo de forma interactiva (BECOME password:)
  EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one <subcomando>
  # Equivalente corto: EXTRA_OPTS="-K" kolla-ansible -i ~/all-in-one <subcomando>
  ```

  *(Si prefieres no repetir el prefijo en la misma sesión de terminal, puedes exportar
  `export EXTRA_OPTS="--ask-become-pass"` al iniciar el despliegue y retirarlo al terminar con
  `unset EXTRA_OPTS`.)*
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
# 🟦 PROPUESTO — elevación interactiva de sudo mediante EXTRA_OPTS
source ~/venv-kolla/bin/activate
EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one bootstrap-servers
```

Al terminar `bootstrap-servers`, **ejecuta obligatoriamente el Paso 7.5.2 (`--phase post` +
contenedor mínimo)** antes de continuar con los pasos 8.2 y 8.3.

### 8.2 Generar y rebalancear los anillos de Swift (antes de `prechecks` y `deploy`)

Una vez superado el Paso 7.5.2 (Docker verificado), construye los tres anillos (`object`, `account`
y `container`) en `/etc/kolla/config/swift/`. El script deriva automáticamente **`STORAGE_IP`** a
partir de la interfaz real declarada en `network_interface` (en el entorno actual: `eth0` →
`172.16.10.2`) y toma **`DOCKER_REGISTRY`** y **`DOCKER_NAMESPACE`** de `/etc/kolla/globals.yml`
(confirmados en el Paso 6, sin fijar un registro concreto):

```bash
# 🟦 PROPUESTO — 3 discos dedicados (d0, d1, d2) y 3 réplicas; IP y registro leídos de globals.yml
NET_IFACE="$(awk -F'"' '/^network_interface:/ {print $2}' /etc/kolla/globals.yml)"
STORAGE_IP="$(ip -4 -o addr show dev "${NET_IFACE}" | awk '{print $4}' | cut -d/ -f1 | head -n1)"
DOCKER_REGISTRY="$(awk -F'"' '/^docker_registry:/ {print $2}' /etc/kolla/globals.yml)"
DOCKER_NAMESPACE="$(awk -F'"' '/^docker_namespace:/ {print $2}' /etc/kolla/globals.yml)"
IMAGE_TAG="2024.1-ubuntu-jammy"
SWIFT_IMAGE="${DOCKER_REGISTRY}/${DOCKER_NAMESPACE}/swift-base:${IMAGE_TAG}"
REPLICAS=3
DISKS="0 1 2"

echo "Interfaz: ${NET_IFACE} · STORAGE_IP: ${STORAGE_IP} · Imagen: ${SWIFT_IMAGE}"
test -n "${STORAGE_IP}" || { echo "ERROR: no se pudo resolver STORAGE_IP desde ${NET_IFACE}"; exit 1; }

mkdir -p /etc/kolla/config/swift
sudo docker pull "${SWIFT_IMAGE}"

# Crear builders (part_power=10, replicas=3, min_part_hours=1)
for ring in object account container; do
    sudo docker run --rm -v /etc/kolla/config/swift/:/etc/kolla/config/swift/ "${SWIFT_IMAGE}" \
        swift-ring-builder "/etc/kolla/config/swift/${ring}.builder" create 10 "${REPLICAS}" 1
done

# Registrar dispositivos en cada anillo (object:6000, account:6001, container:6002)
for i in ${DISKS}; do
    sudo docker run --rm -v /etc/kolla/config/swift/:/etc/kolla/config/swift/ "${SWIFT_IMAGE}" \
        swift-ring-builder /etc/kolla/config/swift/object.builder add "r1z1-${STORAGE_IP}:6000/d${i}" 1
    sudo docker run --rm -v /etc/kolla/config/swift/:/etc/kolla/config/swift/ "${SWIFT_IMAGE}" \
        swift-ring-builder /etc/kolla/config/swift/account.builder add "r1z1-${STORAGE_IP}:6001/d${i}" 1
    sudo docker run --rm -v /etc/kolla/config/swift/:/etc/kolla/config/swift/ "${SWIFT_IMAGE}" \
        swift-ring-builder /etc/kolla/config/swift/container.builder add "r1z1-${STORAGE_IP}:6002/d${i}" 1
done

# Rebalancear los tres anillos (genera los archivos *.ring.gz)
for ring in object account container; do
    sudo docker run --rm -v /etc/kolla/config/swift/:/etc/kolla/config/swift/ "${SWIFT_IMAGE}" \
        swift-ring-builder "/etc/kolla/config/swift/${ring}.builder" rebalance
done

ls -la /etc/kolla/config/swift/
```

### 8.3 Prechecks, descarga de imágenes y punto de control previo a `deploy`

```bash
# 🟦 PROPUESTO — en la VM Linux (con Paso 7.5 superado)
source ~/venv-kolla/bin/activate
EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one prechecks
EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one pull
```

**Punto de retorno recomendado antes de `deploy`:**

1. Apaga limpiamente la VM (`sudo poweroff`).
2. **⛔ PIDE CONFIRMACIÓN AL AUTOR** en el **host Windows** (PowerShell administrador) para crear
   un punto de control con la VM apagada:
   `Checkpoint-VM -Name "<nombre-vm-en-hyperv>" -SnapshotName "antes-de-deploy"`
   *(⚠️ validar en E2a su compatibilidad real con `ExposeVirtualizationExtensions` activo)*.
3. Vuelve a arrancar la VM (`Start-VM -Name "<nombre-vm-en-hyperv>"`).

### 8.4 Despliegue (`deploy`) y generación de credenciales (`post-deploy`)

```bash
# 🟦 PROPUESTO — en la VM Linux (venv-kolla activo)
source ~/venv-kolla/bin/activate
EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one deploy
EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one post-deploy
```

`post-deploy` genera `/etc/kolla/clouds.yaml` y `/etc/kolla/admin-openrc.sh`. **Nunca** versiones
esos archivos en Git.

---

## Paso 9 · Verificación de servicios y seguridad de exposición

> **Se ejecuta en:** VM Linux (`lab-aio`, `venv-kolla` activo).

```bash
# 🟦 PROPUESTO — verificación de los 7 componentes (Keystone, Nova, Neutron, Glance, Cinder, Swift, Horizon)
source /etc/kolla/admin-openrc.sh

# En evidencias públicas, evita volcar el campo `id` del token (X-Auth-Token):
openstack token issue -c expires -c project_id -c user_id
openstack endpoint list
openstack service list
openstack compute service list
openstack network agent list          # debe mostrar agentes OVS, L3, DHCP y metadata
openstack image list
openstack volume service list
openstack object store account show

# Comprobar contenedor libvirt y dominio KVM
sudo docker ps --filter name=nova_libvirt
sudo docker exec nova_libvirt virsh list --all

# Comprobar Horizon y en qué interfaces escuchan los puertos (seguridad §4.7)
curl -I http://172.16.10.250/
sudo ss -tulpn | grep -E ':80|:5000|:8774|:9292|:9696|:8776|:8080'
```

**Comprobación de exposición (§4.7):** verifica que los puertos de Horizon y las API escuchan en la
red interna privada `172.16.10.0/24` (NAT interno de Hyper-V sin reenvío de puertos desde tu red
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
source /etc/kolla/admin-openrc.sh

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

# 6. Swift: crear contenedor, subir y recuperar un objeto
echo "prueba swift e2a" > /tmp/prueba-swift.txt
openstack container create lab-container
openstack object create lab-container /tmp/prueba-swift.txt
openstack object save lab-container /tmp/prueba-swift.txt --file /tmp/prueba-swift-descargado.txt
diff -u /tmp/prueba-swift.txt /tmp/prueba-swift-descargado.txt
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
  EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one destroy --yes-i-really-really-mean-it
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
| `ping 172.16.10.1` da 100 % de pérdida, pero hay salida a Internet | Cortafuegos de Windows bloqueando ICMP Echo Request entrante en `vEthernet (lab-mgmt)` (⚠️ causa más probable, sin confirmar en el host) | `ping -c 3 1.1.1.1` y `ping -c 3 archive.ubuntu.com` en la VM; opcional en Windows: `Get-NetFirewallProfile` y reglas `*Echo*` | No bloquea el Paso 1 si hay salida por IP y por nombre; no es necesario abrir ICMP en el host |
| `kolla-ansible` falla con `Missing sudo password` o error de `getopt` al usar `-K` | `kolla-ansible` no acepta `-K` directo; requiere pasarlo vía `EXTRA_OPTS` | `kolla-ansible --help` | Ejecutar con `EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one <subcomando>` |
| `kolla-ansible pull` da `404` / `manifest unknown` | Registro/etiqueta en `/etc/kolla/globals.yml` sin imágenes `2024.1-ubuntu-jammy` | Repetir la consulta del Paso 6.1 sobre `quay.io/openstack.kolla` y `docker.io/kolla` | Ajustar `docker_registry` y `docker_namespace` al registro que devuelva `2024.1-ubuntu-jammy` (o usar `kolla-build` local si ninguno responde) |
| `prechecks` falla en la VIP | `kolla_internal_vip_address` ocupada (o igual a `<IP_VM>` con `enable_haproxy: "yes"`) | `ip addr` y `ping 172.16.10.250` | Elegir una IP libre en la subred de gestión distinta de `<IP_VM>` |
| Instancias no alcanzan la red externa | `neutron_external_interface` tiene IP asignada | `ip -br addr` en NIC2 | Retirar la IP de NIC2 y dejarla activa para `br-ex` |
| `cinder-volume` falla al iniciar | No existe el VG `cinder-volumes` | `sudo vgs` | Crear PV y VG en el disco de Cinder (Paso 5.1) |
| Contenedores de Swift fallan al iniciar | Faltan particiones `KOLLA_SWIFT_DATA`/XFS, los anillos `.ring.gz` o `STORAGE_IP` no coincide con `network_interface` | `lsblk -o NAME,PARTLABEL,LABEL`, `ls /etc/kolla/config/swift/` y `ip -4 -o addr show dev eth0` | Etiquetar discos (Paso 5.2) y regenerar anillos derivando `STORAGE_IP` de `network_interface` (Paso 8.2) |
| Instancia en `ERROR` | Falta `/dev/kvm` o `nova_compute_virt_type` incorrecto | `kvm-ok` y `sudo docker logs nova_compute` | Completar y verificar [Lab M2-1-01](../../labs/m2-entorno/m2-1-01-verificacion-kvm-anidado/README.md) |
| SSH por IP flotante no responde desde Windows | Falta regla TCP 22 en grupo de seguridad o vNIC de Windows en `lab-provider` | `openstack security group rule list default`; `Get-NetIPAddress` | Añadir regla TCP 22 y verificar `172.16.30.1/24` en `vEthernet (lab-provider)` |

*(Para incidencias específicas de `dbus` y `docker`, consulta la tabla dedicada en el [Paso 7.5](#tabla-de-diagnóstico-del-preflight-dbus-y-docker).)*

---

## Criterios de aceptación y seguridad de la fase E2a

La fase **E2a** solo se considera completada cuando existan evidencias reales (fecha ISO, nodo,
comando y salida real sin editar, sin secretos, sin datos personales ni modelo del equipo) en
[evidencias/m2/](../../evidencias/m2/README.md) para **los siete puntos siguientes**:

1. `/dev/kvm` presente (`kvm_intel` o `kvm_amd` según el host) y arranque de dominio QEMU con
   aceleración `-accel kvm` verificada (`info kvm` → `kvm support: enabled`, no TCG).
2. Todos los servicios activos (`Keystone`, `Nova`, `Neutron`, `Glance`, `Cinder`, `Swift`,
   `Horizon`) y endpoints en el catálogo.
3. Una instancia accesible por SSH mediante IP flotante desde el host Windows.
4. Un volumen de Cinder creado, adjuntado y montado dentro de la instancia.
5. Un contenedor de Swift con un objeto subido y recuperado.
6. Una imagen subida a Glance.
7. Un proyecto y un usuario con rol limitado (`member`) creados en Keystone.

> **Revisión obligatoria antes de publicar evidencias:** elimina o enmascara contraseñas, tokens,
> claves privadas, correos personales, modelos exactos de equipo/CPU y direcciones IP públicas.

---

## Referencias

- [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-caracal-20241)
- [Kolla-Ansible 2024.1 — quickstart](https://docs.openstack.org/kolla-ansible/2024.1/user/quickstart.html)
- [Kolla-Ansible 2024.1 — HAProxy guide](https://docs.openstack.org/kolla-ansible/2024.1/reference/high-availability/haproxy-guide.html)
- [Kolla-Ansible 2024.1 — operating Kolla](https://docs.openstack.org/kolla-ansible/2024.1/user/operating-kolla.html)
- [Kolla-Ansible 2024.1 — Swift guide](https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/swift-guide.html)
- [Kolla-Ansible 2024.1 — Cinder guide](https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/cinder-guide.html)
- [Kolla-Ansible 2024.1 — Neutron guide](https://docs.openstack.org/kolla-ansible/2024.1/reference/networking/neutron.html)
- [QEMU — Invocation](https://www.qemu.org/docs/master/system/invocation.html) y [QEMU Monitor](https://www.qemu.org/docs/master/system/monitor.html)

---

**Anterior:** [M2-1 · Host Hyper-V](m2-1-host-hyperv.md) ·
**Laboratorio asociado:** [Lab M2-2-01 · AIO completo](../../labs/m2-entorno/m2-2-01-aio-completo/README.md) ·
**Siguiente:** [M2-3 · Multinodo sobre Hyper-V](m2-3-multinodo-hyperv.md)
