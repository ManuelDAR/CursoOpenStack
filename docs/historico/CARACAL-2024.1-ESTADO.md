# Caracal 2024.1: estado histórico

**Implementación abandonada.** No sigas estos procedimientos para instalar. La implementación activa
del proyecto es **OpenStack 2026.1** (evidencias futuras en `evidencias/2026.1/`).

## Entorno probado (con evidencia exacta)

| Dato | Valor | Evidencia (archivo y líneas) |
|---|---|---|
| Sistema operativo (VM) | `Ubuntu 24.04.5 LTS` (`noble`, imagen cloud) | [`2026-12-23_m2-2-paso1_so-red-discos_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-23_m2-2-paso1_so-red-discos_lab-aio.md#L15-L20) |
| Python (`venv-kolla`) | `3.12.3` | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md#L741) |
| `ansible-core` | `2.16.20` | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md#L734-L735) |
| Kolla-Ansible | `18.8.1` (`18.8.1.dev21`, rama `unmaintained/2024.1`, colección `openstack.kolla:1.0.0`) | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md#L732-L733) y [`2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md#L60-L77) |
| `python-openstackclient` | `6.6.1` (instalado con `-c https://releases.openstack.org/constraints/upper/2024.1`) | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md#L744-L745) |
| Docker Engine | `29.10.2` (`build 57d3ebd`, `CgroupDriver=systemd`, `CgroupVersion=2`, `StorageDriver=overlayfs`, repo `https://download.docker.com/linux/ubuntu` `noble/stable`) | [`2026-12-25_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md#L114-L134), [L240](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md#L240), [L269](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md#L269), [L281-L285](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md#L281-L285), [L302](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md#L302) y [`2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md#L79-L80) |
| Base de imágenes | Ubuntu Jammy (`2024.1-ubuntu-jammy`, derivada de `kolla_base_distro: "ubuntu"` y `openstack_release: "2024.1"`) | [`2026-12-25_m2-2-paso6_registro-imagenes_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso6_registro-imagenes_lab-aio.md#L61-L64) y [`2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2454-L2462), [L2558-L2560](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2558-L2560) |

## Hasta dónde se llegó

Se ejecutaron y archivaron los pasos hasta **M2-2 Paso 8.3 (`prechecks` completado y fallo en `pull`)**:

- **M2-1 y KVM en kernel:** host Hyper-V, switches (`lab-mgmt`, `lab-provider`, `lab-nat`), VM
  `00-os-ubuntu2404-aio` (`lab-aio`), regla ICMPv4 en Windows (corrigiendo el `ping` perdido a
  `172.16.10.1`) y `/dev/kvm` + `kvm_intel` + `kvm-ok`.
- **M2-2 Pasos 1–7.5:** SO, red (`172.16.10.2/24`), `chrony`, `venv-kolla`, LVM `cinder-volumes`,
  3 discos XFS Swift (`d0`–`d2`), `globals.yml`, `passwords.yml` (`chmod 600`) y preflight
  `dbus`/`docker` (`pre`, `post` y `hello-world` con `--network none`).
- **Paso 8.1 (`bootstrap-servers`):** `ok=36 changed=12 unreachable=0 failed=0`
  ([`2026-12-25_m2-2-paso8-1_bootstrap-servers_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-1_bootstrap-servers_lab-aio.md#L203-L204)).
- **Paso 8.2 (anillos Swift):** fallo al descargar `docker.io/kolla/swift-base:2024.1-ubuntu-jammy`;
  anillos generados de forma nativa con `swift-ring-builder` del paquete Ubuntu `swift`
  (`2.33.0-0ubuntu1.2`, presencia de los 6 archivos `.builder`/`.ring.gz` confirmada por `stat` en
  `prechecks`, [`2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L767-L772)).
- **Paso 8.3 (`prechecks` y `pull`):** `prechecks` finalizó sin errores (`ok=119 changed=0 failed=0
  skipped=142`, [`2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L1181-L1182));
  `kolla-ansible pull` falló en el primer rol (`common`). **No se llegó a `deploy` ni `post-deploy`.**

## Fallos exactos de registro e imágenes comprobadas

### 1. Respuesta textual del Paso 6 y contradicción no explicada con Docker Hub

En [`2026-12-25_m2-2-paso6_registro-imagenes_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso6_registro-imagenes_lab-aio.md#L10-L17),
la consulta de etiquetas devolvió textualmente:

```text
=== quay.io/openstack.kolla/keystone (etiquetas 2024.1*) ===
[]
=== docker.io/kolla/keystone (etiquetas 2024.1*) ===
[('2024.1-debian-bookworm', '2025-10-25T08:42:34.080839Z'), ('2024.1-rocky-9', '2025-10-25T08:42:33.033187Z'), ('2024.1-debian-bookworm-aarch64', '2025-10-25T08:39:27.90115Z'), ('2024.1-ubuntu-jammy', '2025-10-18T08:34:07.712947Z')]
=== quay.io/openstack.kolla/swift-base (etiquetas 2024.1*) ===
[]
=== docker.io/kolla/swift-base (etiquetas 2024.1*) ===
[('2024.1-debian-bookworm-aarch64', '2025-10-25T09:29:30.894129Z'), ('2024.1-debian-bookworm', '2025-10-25T09:23:25.837494Z'), ('2024.1-rocky-9', '2025-10-25T09:05:40.327021Z'), ('2024.1-ubuntu-jammy', '2025-10-18T08:59:31.994913Z')]
```

Con base en esa respuesta se configuró `docker_registry: "docker.io"` y `docker_namespace: "kolla"`
en `/etc/kolla/globals.yml` ([L114 y L121](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso6_registro-imagenes_lab-aio.md#L114-L121)).
Sin embargo, al intentar descargar:

- **Paso 8.2 (`swift-base` en `docker.io/kolla`):** `sudo docker pull
  docker.io/kolla/swift-base:2024.1-ubuntu-jammy` devolvió `pull access denied for kolla/swift-base,
  repository does not exist or may require 'docker login'` ([`2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md#L1-L2));
  `https://hub.docker.com/v2/repositories/kolla/swift-base/` respondió **`HTTP 404`** (`object not
  found`, [L26-L34](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md#L26-L34))
  y `https://registry-1.docker.io/v2/kolla/swift-base/manifests/2024.1-ubuntu-jammy` respondió
  **`HTTP 401`** ([L38-L39](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md#L38-L39)).
- **Paso 8.3 (`kolla-ansible pull` contra `docker.io/kolla`):** falló en `TASK [service-images-pull
  : common | Pull images]` con `docker.errors.ImageNotFound: 404 Client Error ... Not Found ("pull
  access denied ..., repository does not exist or may require 'docker login'")` para las tres
  imágenes del rol `common`:
  - `docker.io/kolla/fluentd:2024.1-ubuntu-jammy` ([L2454](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2454))
  - `docker.io/kolla/kolla-toolbox:2024.1-ubuntu-jammy` ([L2458](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2458))
  - `docker.io/kolla/cron:2024.1-ubuntu-jammy` ([L2462](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2462))
  - Resumen: `PLAY RECAP: localhost : ok=5 changed=0 unreachable=0 failed=1` ([L2464-L2465](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2464-L2465)).
- **Contradicción no explicada:** la divergencia entre el Paso 6 (donde el endpoint `/tags/` de
  Docker Hub listó `2024.1-ubuntu-jammy` para `kolla/keystone` y `kolla/swift-base`) y los fallos
  posteriores (`HTTP 404` / `HTTP 401` / `pull access denied` en los Pasos 8.2 y 8.3) queda
  **no explicada** (sin evidencia de su causa interna en Docker Hub).

### 2. Comprobaciones en Quay.io (alcance limitado a las imágenes comprobadas)

Tras el fallo en Docker Hub se cambió `/etc/kolla/globals.yml` a `docker_registry: "quay.io"` y
`docker_namespace: "openstack.kolla"` ([`2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2562-L2566)).
La ausencia de etiquetas `2024.1` en `quay.io/openstack.kolla` quedó probada **únicamente para las
imágenes comprobadas** (no se inspeccionó el resto del catálogo):

- `keystone` y `swift-base`: `[]` en API `filter_tag_name=like:2024.1` ([`paso6` L10-L15](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso6_registro-imagenes_lab-aio.md#L10-L15)).
- `fluentd`, `kolla-toolbox`, `cron` y `swift-base`: `no such manifest` con `sudo docker manifest
  inspect ...:2024.1-ubuntu-jammy` ([`paso8-3` L2490-L2504](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2490-L2504))
  y `0` etiquetas `2024.1` en API completa `onlyActiveTags=false&limit=100` (`has_additional:
  False`, [L2567-L2713](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2567-L2713);
  `fluentd`, `cron` y `kolla-toolbox` listaron 26 etiquetas de `2025.1` a `2026.2` y `master`, y
  `swift-base` solo `master-ubuntu-noble`).

## Motivo del abandono y descarte de reconstrucción

No estaban disponibles las imágenes `2024.1-ubuntu-jammy` comprobadas ni en `docker.io/kolla`
(`swift-base`, `fluentd`, `kolla-toolbox`, `cron`) ni en `quay.io/openstack.kolla` (`keystone`,
`fluentd`, `kolla-toolbox`, `cron`, `swift-base`).

En [`2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md`](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-2_anillos-swift_lab-aio.md#L63-L67)
se comprobó que `kolla-build` no estaba instalado (`kolla-build no encontrado`, `Package(s) not
found: kolla`). **No se intentó reconstruir imágenes localmente**; la opción **se descartó por
riesgo** de introducir problemas nuevos ajenos al objetivo del curso.

No hay nube Caracal desplegada que actualizar. El paso a OpenStack 2026.1 Gazpacho es una
instalación nueva, no una actualización. El salto SLURP soportado es 2025.1 Epoxy → 2026.1,
saltando 2025.2; un salto directo Caracal 2024.1 → 2026.1 no está soportado ni probado (fuente:
`VERIFICACION-2026.1-2026-12-26.md`; las etiquetas `2026.1-*` aparecen publicadas en Quay.io en
[`paso8-3` L2618-L2637](../../evidencias/historico/caracal-2024.1/2026-12-25_m2-2-paso8-3_prechecks-y-pull_lab-aio.md#L2618-L2637)).

## Qué quedó confirmado y qué quedó sin evidencia

- **Confirmado con evidencia:** host Hyper-V y red virtual (`lab-mgmt`, `lab-provider`, `lab-nat`),
  regla ICMPv4 en Windows, `/dev/kvm` + `kvm_intel` + `kvm-ok`, Ubuntu `24.04.5 LTS`, `venv-kolla`
  (`Python 3.12.3`, `ansible-core 2.16.20`, `kolla-ansible 18.8.1`, `openstack 6.6.1`), discos
  Cinder LVM y Swift XFS (`d0`–`d2`), `passwords.yml` `chmod 600`, `dbus` activo, Docker `29.10.2`
  y `hello-world`, `bootstrap-servers` (`failed=0`), existencia de los 6 archivos de anillos Swift
  en `prechecks`, `prechecks` (`failed=0`), fallo de `pull` en `docker.io/kolla` y ausencia de
  etiquetas `2024.1` en las imágenes comprobadas de `quay.io/openstack.kolla`.
- **Sin evidencia:**
  - Ejecución directa de `kolla-ansible pull` contra `quay.io/openstack.kolla` (el `pull` ejecutado
    apuntaba a `docker.io/kolla`).
  - Causa interna de la contradicción de Docker Hub entre el Paso 6 (`/tags/`) y los Pasos 8.2–8.3
    (`404`/`401`).
  - Intentos de reconstrucción con `kolla-build` o investigación adicional de repositorios `kolla`
    / `openstack/requirements` (no se intentó reconstruir).
  - Prueba activa de arranque QEMU con `-accel kvm` (`info kvm` / CirrOS).
  - Salida de ejecución directa de `apt install swift` y del script nativo de anillos Swift (solo
    consta el script en `paso8-2` y la existencia de los archivos por `stat` en `paso8-3`).
  - Evidencias retroactivas (`sshd -T`, segunda captura estable de `chrony`, persistencia de red
    tras reinicios, restauración de *checkpoint* apagada).
  - Ejecución de `deploy`, `post-deploy` y pruebas funcionales (Pasos 8.4–10).

## Ubicación final de las evidencias originales

Todas las evidencias originales de Caracal 2024.1 (sin modificar su contenido) se archivaron en
[`evidencias/historico/caracal-2024.1/`](../../evidencias/historico/caracal-2024.1/README.md).
