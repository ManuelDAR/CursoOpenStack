# Evidencias activas — OpenStack 2026.1 Gazpacho

> 🟨 **Estado: en progreso (M2-1 y Lab M2-1-01 🟩 verificados el 2026-12-27; despliegue M2-2 de
> OpenStack 2026.1 siguiente paso).** Índice maestro de evidencias de la **instalación nueva** de
> **OpenStack 2026.1 Gazpacho (SLURP)** en la fase E2a y fases posteriores. El intento anterior con
> Caracal 2024.1 quedó archivado aparte en
> [`evidencias/historico/caracal-2024.1/`](../historico/caracal-2024.1/README.md) y documentado en
> [CARACAL-2024.1-ESTADO.md](../../docs/historico/CARACAL-2024.1-ESTADO.md).

---

## Reglas para archivar evidencias en `evidencias/2026.1/`

1. **Nombre ISO:** `<AAAA-MM-DD>_<paso-o-lab>_<qué-comprueba>_<nodo>.md`.
2. **Privacidad obligatoria antes de publicar:** revisa que no haya direcciones IP públicas,
   usuarios personales, correos, nombres reales de equipo, modelos concretos de PC/CPU (usa
   «host de laboratorio (Intel)» o «(AMD)»), tokens (`X-Auth-Token`) ni contraseñas.
3. **Informes de scripts con prefijo `local-`:** scripts como
   [`scripts/03-preflight-kolla.sh`](../../scripts/03-preflight-kolla.sh) escriben inicialmente
   `local-*.md` (excluido por `.gitignore`). Revisa privacidad, completa la sección de
   interpretación y renombra retirando `local-` antes de versionar.
4. **Salida sin editar:** conserva errores, reintentos y advertencias reales; nunca maquilles una
   salida.

---

## 1. Evidencias esperadas en el host Windows (M2-1)

| Archivo | Qué comprueba | Estado |
|---|---|---|
| [`2026-12-27_m2-1_host-hyperv_host-windows.md`](2026-12-27_m2-1_host-hyperv_host-windows.md) | Windows, Hyper-V, `Get-VMHostSupportedVersion`, `Get-VMSwitch`, `Get-NetNat` y revisión de advertencias (`01-verificar-host.ps1`) | 🟩 Verificado |
| [`2026-12-27_m2-1_switches-nat_host-windows.md`](2026-12-27_m2-1_switches-nat_host-windows.md) | Conmutadores `lab-mgmt` y `lab-provider`, IPs `vEthernet` (`172.16.10.1/24`, `172.16.30.1/24`) y `lab-nat` (`01-creacion-de-conmutadores.ps1`) | 🟩 Verificado |
| [`2026-12-27_m2-1_creacion-vm-lab-aio_host-windows.md`](2026-12-27_m2-1_creacion-vm-lab-aio_host-windows.md) | Parámetros elegidos, modo de disco OS (`DeferCloudInit`), `Time Synchronization=False`, `cinder.vhdx` 256 GB y verificación tras crear la VM (`02-crear-vms-lab.ps1`) | 🟩 Verificado |
| `<AAAA-MM-DD>_m2-1_inventario-vm-lab-aio_host-windows.md` | Inventario técnico completo de `lab-aio`: Gen 2, memoria estática, anidación, MAC spoofing, discos SO + Cinder y *Time Synchronization* desactivado (`03-inventario-vm.ps1`) | ⏳ Opcional *(recomendado al apagar la VM)* |

---

## 2. Evidencias esperadas en la VM `lab-aio` (M2-1-01 y M2-2 · E2a)

| Paso / Lab | Archivo propuesto | Qué comprueba | Estado |
|---|---|---|---|
| **M2-2 Paso 1** | `<AAAA-MM-DD>_m2-2-paso1_so-red-discos_lab-aio.md` | Ubuntu 24.04 LTS (Noble), `ip -br addr` (NIC1 con IP estática, NIC2 UP sin IP), conectividad Internet (`1.1.1.1` y DNS), `lsblk` | ⏳ Pendiente |
| **M2-2 Paso 2** | `<AAAA-MM-DD>_m2-2-paso2_hostname-hosts-ntp_lab-aio.md` | `hostnamectl`, `/etc/hosts`, `sshd -T` (solo clave), `chronyc tracking` estabilizado | ⏳ Pendiente |
| **Lab M2-1-01 (Partes 1 y 2 unificadas)** | [`2026-12-27_m2-1-01_kvm-anidado_lab-aio.md`](2026-12-27_m2-1-01_kvm-anidado_lab-aio.md) | Ubuntu 24.04.5 LTS, `lscpu` (`VT-x`), `vmx`/`svm`, `/dev/kvm`, `lsmod` (`kvm_intel`), `kvm-ok`, integridad CirrOS `MD5SUMS`, arranque `qemu-system-x86_64 -accel kvm` sin TCG e `info kvm` → `enabled` (`02-verificar-kvm.sh`) | 🟩 Verificado |
| **M2-2 Paso 4** | `<AAAA-MM-DD>_m2-2-paso4_venv-kolla-ansible_lab-aio.md` | `venv-kolla`, `ansible-core` (`>=2.19`), `kolla-ansible` (`22.x` `stable/2026.1`), `ansible-collection-kolla` (`9.x`), `python-openstackclient` (`9.0.1`) | ⏳ Pendiente |
| **M2-2 Paso 5** | `<AAAA-MM-DD>_m2-2-paso5_cinder-lvm_lab-aio.md` | PV y grupo de volúmenes LVM `cinder-volumes` (`sudo vgs`, `lsblk`) | ⏳ Pendiente |
| **M2-2 Paso 6** | `<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md` | Consulta reproducible a `quay.io/openstack.kolla` confirmando etiquetas `2026.1-ubuntu-noble` desde la VM | ⏳ Pendiente |
| **M2-2 Pasos 6–7** | `<AAAA-MM-DD>_m2-2-pasos6-7_globals-passwords_lab-aio.md` | `/etc/kolla/globals.yml` (sin secretos) y permisos `600` de `/etc/kolla/passwords.yml` | ⏳ Pendiente |
| **M2-2 Paso 7.5** | `<AAAA-MM-DD>_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md` | Preflight `03-preflight-kolla.sh` (`--phase pre` y `--phase post`) + `sudo docker run --rm --network none hello-world` | ⏳ Pendiente |
| **M2-2 Paso 8** | `<AAAA-MM-DD>_m2-2-paso8_despliegue-kolla_lab-aio.md` | `bootstrap-servers`, `prechecks --use-test-images`, `pull` (con *digests*), checkpoint apagado, `deploy` y `post-deploy` | ⏳ Pendiente |

---

## 3. Evidencias de cierre de E2a (Lab M2-2-01 · 6 criterios de aceptación)

| Criterio E2a | Archivo propuesto | Estado |
|---|---|---|
| 1. KVM anidado + arranque QEMU `-accel kvm` | [`2026-12-27_m2-1-01_kvm-anidado_lab-aio.md`](2026-12-27_m2-1-01_kvm-anidado_lab-aio.md) | 🟩 Verificado |
| 2. Servicios activos y catálogo (incl. ProxySQL, Cinder LVM, OVS, Horizon) | `<AAAA-MM-DD>_m2-2-01_servicios-y-catalogo_lab-aio.md` | ⏳ Pendiente |
| 3. SSH por IP flotante desde el host Windows | `<AAAA-MM-DD>_m2-2-01_ssh-floating-ip_host-windows.md` | ⏳ Pendiente |
| 4. Volumen Cinder creado, adjuntado y montado | `<AAAA-MM-DD>_m2-2-01_cinder-volumen_lab-aio.md` | ⏳ Pendiente |
| 5. Imagen subida a Glance (`cirros-0.6.2`) | `<AAAA-MM-DD>_m2-2-01_glance-imagen_lab-aio.md` | ⏳ Pendiente |
| 6. Proyecto y usuario con rol `member` en Keystone | `<AAAA-MM-DD>_m2-2-01_keystone-rol_lab-aio.md` | ⏳ Pendiente |

> Actualiza esta tabla conforme vayas archivando evidencias reales de **OpenStack 2026.1 Gazpacho**
> y registra las versiones reales obtenidas en
> [Requisitos y versiones §8](../../docs/00-requisitos-y-versiones.md#8-registro-de-versiones-openstack-20261-gazpacho).
