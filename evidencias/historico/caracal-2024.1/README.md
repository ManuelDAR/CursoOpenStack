# Evidencias del módulo M2 — Fase E2a (Host Hyper-V y Perfil A AIO)

> 🟨 **Estado: ejecución en curso (E2a parcial).** Este directorio recoge las capturas y salidas
> reales de la fase **E2a** ([M2-1](../../../docs/02-laboratorio/m2-1-host-hyperv.md) y
> [M2-2](../../../docs/02-laboratorio/m2-2-aio-hyperv.md)). Ya existen evidencias reales de M2-1 y de
> los Pasos 1–7 de M2-2; faltan las evidencias retroactivas, la prueba activa de arranque QEMU con
> KVM, el registro de imágenes (Paso 6), el preflight `dbus`/`docker` (Paso 7.5), las capturas
> pendientes del host Windows y los Pasos 8–10 (despliegue y criterios de aceptación). Mientras no
> se completen los siete criterios de aceptación, la fase E2a no puede marcarse 🟩.

---

## Convención de nombres y privacidad

- Formato ISO obligatorio: **`AAAA-MM-DD_<laboratorio-o-paso>_<qué-comprueba>_<nodo>.md`** (o
  `.txt` / `.png` recortado y sin datos personales).
- **Prefijo `local-` obligatorio para borradores o salidas generadas por scripts:** todo archivo
  creado automáticamente por un script o pendiente de revisión de privacidad lleva prefijo
  **`local-`** (excluido automáticamente por `.gitignore`). Solo se renombra sin `local-` tras
  revisar que no contiene secretos, tokens, datos personales ni el modelo exacto del equipo.
- **Neutralidad de hardware:** el host de laboratorio puede ser Intel o AMD y cambiar entre
  ejecuciones. No escribas el modelo del equipo ni del procesador en guías ni evidencias; indica
  **`host de laboratorio (Intel)`** o **`host de laboratorio (AMD)`** según corresponda.

---

## Índice y estado de evidencias de E2a

### 1. Evidencias archivadas en este directorio

| Paso / Criterio E2a | Archivo | Estado | Qué demuestra / notas |
|---|---|---|---|
| M2-1 · Verificación previa del host Windows | [`2026-12-23_m2-1_host-hyperv_host-windows.md`](2026-12-23_m2-1_host-hyperv_host-windows.md) | 🟨 Ejecutado | `HypervisorPresent: True`, servicios `vmms`/`vmcompute` activos, versiones de VM hasta `12.0`, 0 redes `NetNat` previas (nombre de equipo y modelo de CPU redactados) |
| M2-1 · Inventario de la VM en Hyper-V | [`2026-12-23_m2-1_inventario-vm_host-windows.md`](2026-12-23_m2-1_inventario-vm_host-windows.md) | 🟨 Ejecutado | Gen 2, versión `12.0`, memoria estática, `ExposeVirtualizationExtensions: True`, `MacAddressSpoofing: On` en ambas NIC, `Sincronización de hora: False`, 5 VHDX + `seed.iso`, 1 *checkpoint* apagada |
| **Criterio 1 (parte A)** · Lab M2-1-01 KVM en kernel | [`2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`](2026-12-23_m2-1-01_kvm-anidado_lab-aio.md) | 🟨 Parcial | `VT-x`, 20 vCPU/flags, `/dev/kvm`, `kvm` + `kvm_intel`, `kvm-ok` positivo (en host AMD: `AMD-V`/`svm`/`kvm_amd`). Falta la prueba activa QEMU con `-accel kvm` |
| M2-2 · Paso 1 (SO, red, conectividad y discos) | [`2026-12-23_m2-2-paso1_so-red-discos_lab-aio.md`](2026-12-23_m2-2-paso1_so-red-discos_lab-aio.md) | 🟨 Ejecutado | Ubuntu 24.04.5 LTS (`noble`, imagen cloud), `eth0` `172.16.10.2/24`, `eth1` UP sin IPv4, Internet funcional (`ping google.com` 0 % pérdida pese a 100 % pérdida hacia `172.16.10.1`), 5 discos visibles |
| M2-2 · Paso 2 (hostname, `/etc/hosts` y `chrony`) | [`2026-12-23_m2-2-paso2_hostname-hosts-ntp_lab-aio.md`](2026-12-23_m2-2-paso2_hostname-hosts-ntp_lab-aio.md) | 🟨 Parcial | `lab-aio`, `172.16.10.2 lab-aio` en `/etc/hosts`, `chrony` sincronizado (falta segunda captura estable de `chronyc tracking` y verificación `sshd -T`) |
| M2-2 · Paso 4 (`venv`, Ansible, Kolla-Ansible y CLI) | [`2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md`](2026-12-23_m2-2-paso4_venv-kolla-ansible_lab-aio.md) | 🟨 Ejecutado | `kolla-ansible 18.8.1`, `ansible [core 2.16.20]`, `Python 3.12.3`, `openstack 6.6.1`, colecciones Galaxy (`openstack.kolla:1.0.0`) |
| M2-2 · Pasos 5–7 (Cinder LVM, Swift XFS y `passwords.yml`) | [`2026-12-23_m2-2-pasos5-7_discos-globals-passwords_lab-aio.md`](2026-12-23_m2-2-pasos5-7_discos-globals-passwords_lab-aio.md) | 🟨 Parcial | VG `cinder-volumes` en `sdb`, GPT `KOLLA_SWIFT_DATA` + XFS `d0`/`d1`/`d2`, `passwords.yml` `chmod 600` (falta captura retroactiva de `globals.yml` sin secretos y prueba de registros del Paso 6) |

### 2. Evidencias pendientes en el host Windows (M2-1)

| Paso | Nombre de archivo propuesto | Estado | Qué debe demostrar (solo lectura, sin inventar salidas) |
|---|---|---|---|
| M2-1 §A.3 · Conmutadores, IP y NAT | `AAAA-MM-DD_m2-1_red-switches-nat_host-windows.md` | ⏳ Pendiente | Salida real tras crear la red: `Get-VMSwitch`, `Get-NetIPAddress` en `vEthernet (lab-mgmt)` y `vEthernet (lab-provider)`, y `Get-NetNat` |
| M2-1 §A.5–§A.6 · Anidación, MAC spoofing y hora (salida directa) | `AAAA-MM-DD_m2-1_vm-anidacion-mac-hora_host-windows.md` | ⏳ Pendiente | Salida directa en crudo de `Get-VMProcessor`, `Get-VMNetworkAdapter`, `Get-VMIntegrationService` y `Get-VMMemory` (complemento sin tablas rotas al inventario de la VM) |
| M2-1 · Cortafuegos ICMP en `lab-mgmt` *(opcional)* | `AAAA-MM-DD_m2-1_firewall-icmp-opcional_host-windows.md` | ⏳ Opcional | `Get-NetFirewallProfile` y reglas `*Echo*` para confirmar si el cortafuegos de Windows bloquea el ping hacia `172.16.10.1` |
| M2-2 Paso 8.3 · Checkpoint con VM apagada | `AAAA-MM-DD_m2-2_checkpoint-apagada_host-windows.md` | ⏳ Pendiente | Creación y prueba de restauración de *checkpoint* con la VM apagada y virtualización anidada activa (pendiente #9 en `00-requisitos-y-versiones.md §9`) |

### 3. Evidencias pendientes de la VM (`lab-aio`) y criterios de aceptación E2a

| Paso / Criterio E2a | Nombre de archivo esperado | Estado | Qué debe demostrar |
|---|---|---|---|
| **Criterio 1 (parte B)** · Arranque QEMU con KVM forzado | `AAAA-MM-DD_m2-1-01_arranque-qemu-kvm_lab-aio.md` | ⏳ Pendiente | Integridad de CirrOS (`md5sum -c`), arranque con `qemu-system-x86_64 -accel kvm` (sin retroceso a TCG), tiempo hasta `cirros login:`, `info kvm` (`kvm support: enabled`) y `info accelerators` (`[kvm]`), cierre limpio |
| M2-2 · Retroactivas Pasos 1–7 | `AAAA-MM-DD_m2-2-retro_estado-post-reinicio_lab-aio.md` y `AAAA-MM-DD_m2-2-retro_ssh-globals-permisos_lab-aio.md` | ⏳ Pendiente | Comandos de solo lectura de la sección «Evidencias retroactivas» más abajo (incluyendo segunda captura estable de `chrony`, `sshd -T`, `globals.yml` sin secretos y persistencia de red tras reinicios con imagen cloud) |
| M2-2 · Paso 6 (comprobación de registros) | `AAAA-MM-DD_m2-2-paso6_registro-imagenes_lab-aio.md` | ⏳ Pendiente | Consulta reproducible en `quay.io/openstack.kolla` y `docker.io/kolla` (`keystone` y `swift-base`) antes de fijar `docker_registry` / `docker_namespace` |
| M2-2 · Paso 7.5 (preflight `dbus` y `docker`) | `AAAA-MM-DD_m2-2-paso7-5_preflight-dbus-docker_lab-aio.md` | ⏳ Pendiente | Salida de `scripts/03-preflight-kolla.sh` antes (`--phase pre`) y después (`--phase post`) de `bootstrap-servers`, más contenedor mínimo de prueba (`--network none`) |
| M2-2 · Paso 8.2 (anillos de Swift) | `AAAA-MM-DD_m2-2-paso8_anillos-swift_lab-aio.md` | ⏳ Pendiente | `STORAGE_IP` derivada de `network_interface` (`172.16.10.2`), creación/rebalanceo de `object`, `account`, `container` (3 discos, 3 réplicas) y `ls -la /etc/kolla/config/swift/` |
| M2-2 · Pasos 8.1, 8.3–8.4 (despliegue Kolla) | `AAAA-MM-DD_m2-2_kolla-deploy_lab-aio.md` | ⏳ Pendiente | Resumen (`PLAY RECAP`) de `bootstrap-servers`, `prechecks`, `pull` (con *digests* reales de las imágenes), `deploy` y `post-deploy` |
| **Criterio 2** · Servicios, catálogo y puertos | `AAAA-MM-DD_m2-2-01_servicios-y-catalogo_lab-aio.md` | ⏳ Pendiente | `openstack service list`, `endpoint list`, `compute service list`, `network agent list`, `volume service list`, `object store account show`, `docker exec nova_libvirt virsh list --all`, `curl -I` a Horizon y `ss -tulpn` confirmando no exposición a Internet |
| **Criterio 3** · SSH por IP flotante | `AAAA-MM-DD_m2-2-01_ssh-floating-ip_host-windows.md` | ⏳ Pendiente | `openstack server list` (`ACTIVE` + IP flotante) y sesión SSH real desde PowerShell en el host Windows a `cirros@172.16.30.<X>` |
| **Criterio 4** · Volumen Cinder montado | `AAAA-MM-DD_m2-2-01_cinder-volumen_lab-aio.md` | ⏳ Pendiente | `openstack volume list` (`in-use`) + `lsblk` y `df -h /mnt` dentro de la instancia mostrando escritura real |
| **Criterio 5** · Contenedor y objeto Swift | `AAAA-MM-DD_m2-2-01_swift-objeto_lab-aio.md` | ⏳ Pendiente | `openstack container create`, `object create`, `object save` y comprobación de integridad (`diff` o `sha256sum`) |
| **Criterio 6** · Imagen en Glance | `AAAA-MM-DD_m2-2-01_glance-imagen_lab-aio.md` | ⏳ Pendiente | `openstack image create` y `openstack image show cirros-0.6.2` (`status: active`) |
| **Criterio 7** · Proyecto y usuario Keystone | `AAAA-MM-DD_m2-2-01_keystone-rol_lab-aio.md` | ⏳ Pendiente | Creación de `lab-proyecto` y `lab-usuario`, asignación del rol `member` y salida de `openstack role assignment list --project lab-proyecto --names` |

---

## Evidencias retroactivas (capturadas después de ejecutar los Pasos 1–7)

> **Importante:** todas las evidencias de esta sección se etiquetan en su cabecera como
> **«capturada después de ejecutar»**. Los comandos son estrictamente de **solo lectura** y sirven
> para documentar el estado real resultante de pasos ya ejecutados sin volver a modificar el
> sistema.

### A. Estado persistente tras reinicio con imagen cloud + segunda captura de `chrony`

> **Observación del autor (pendiente de captura):** con la VM instalada mediante imagen cloud
> (`cloud-init`), tras varios reinicios la configuración de red (`eth0` con `172.16.10.2/24`,
> `eth1` activa sin IP) **no se revirtió**. Ejecuta el bloque siguiente para dejar constancia
> verificable de esa persistencia y del *skew* ya estabilizado en `chrony`.

Archivo destino (tras revisar privacidad): `AAAA-MM-DD_m2-2-retro_estado-post-reinicio_lab-aio.md`

```bash
# 🟦 PROPUESTO — SOLO LECTURA (VM lab-aio · evidencia capturada después de ejecutar)
uptime -s
hostnamectl
ip -br addr
ip route
cat /etc/hosts
ls -la /etc/netplan/ /etc/cloud/cloud.cfg.d/
chronyc tracking
chronyc sources -v
```

### B. Endurecimiento SSH, versiones en `venv`, discos, `globals.yml` y permisos de `passwords.yml`

Archivo destino (tras revisar privacidad): `AAAA-MM-DD_m2-2-retro_ssh-globals-permisos_lab-aio.md`

```bash
# 🟦 PROPUESTO — SOLO LECTURA (VM lab-aio · evidencia capturada después de ejecutar)
# 1. Endurecimiento SSH solo por clave (Paso 2)
sudo sshd -T | grep -E '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication|permitrootlogin) '
ls -la /etc/ssh/sshd_config.d/

# 2. Versiones instaladas en el entorno virtual (Paso 4)
source ~/venv-kolla/bin/activate
kolla-ansible --version
ansible --version
openstack --version
ansible-galaxy collection list

# 3. Almacenamiento Cinder y Swift (Paso 5)
sudo vgs
lsblk -o NAME,SIZE,TYPE,PARTLABEL,FSTYPE,LABEL,MOUNTPOINT

# 4. Configuración de globals.yml sin comentarios ni secretos (Paso 6)
#    (Revisa antes que no añadiste contraseñas ni claves en globals.yml)
grep -Ev '^\s*(#|$)' /etc/kolla/globals.yml

# 5. Permisos de passwords.yml (Paso 7 — NUNCA imprimir su contenido)
ls -l /etc/kolla/passwords.yml
stat -c '%a %U:%G %n' /etc/kolla/passwords.yml
```

### C. Comprobaciones pendientes en el host Windows (solo lectura)

Archivo destino (tras revisar privacidad y redactar el nombre del equipo si aparece):
`AAAA-MM-DD_m2-1_red-switches-nat_host-windows.md` y
`AAAA-MM-DD_m2-1_vm-anidacion-mac-hora_host-windows.md`

```powershell
# 🟦 PROPUESTO — SOLO LECTURA (host Windows · PowerShell administrador · evidencia capturada después de ejecutar)
# 1. Conmutadores, IPs en adaptadores vEthernet y red NAT
Get-VMSwitch | Select-Object Name, SwitchType
Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.InterfaceAlias -like 'vEthernet (lab-*' } |
    Select-Object InterfaceAlias, IPAddress, PrefixLength
Get-NetNat | Select-Object Name, InternalIPInterfaceAddressPrefix

# 2. Anidación, MAC spoofing, memoria estática y servicio de hora en la VM
$vm = "<nombre-vm-en-hyperv>"
Get-VMProcessor -VMName $vm | Select-Object VMName, Count, ExposeVirtualizationExtensions
Get-VMMemory -VMName $vm | Select-Object VMName, Startup, DynamicMemoryEnabled
Get-VMNetworkAdapter -VMName $vm | Select-Object VMName, Name, SwitchName, MacAddressSpoofing
Get-VMIntegrationService -VMName $vm | Select-Object VMName, Name, Enabled
```

---

## Plantilla de captura por paso

Copia esta plantilla para crear cada archivo en `evidencias/m2/`:

````markdown
# Evidencia: <título descriptivo del paso o criterio>

| Campo | Valor |
|---|---|
| **Fecha** | AAAA-MM-DD |
| **Nodo / Entorno** | `host de laboratorio (Intel/AMD)` o `lab-aio` (Perfil A) |
| **Módulo / Laboratorio** | M2-1 / M2-2 / Lab M2-1-01 / Lab M2-2-01 |
| **Tipo de captura** | En ejecución / Capturada después de ejecutar |
| **Usuario / Privilegios** | `<usuario-sin-datos-personales>` (estándar / sudo / administrador) |
| **Comando(s)** | `<comandos exactos ejecutados>` |
| **Versión relevante** | OpenStack 2024.1 Caracal · Kolla-Ansible `<versión real>` |

## Salida real (sin editar, solo enmascarando secretos o modelo de equipo si existieran)

```text
<pegar aquí la salida exacta del terminal>
```

## Interpretación y comprobación

- Qué demuestra esta salida respecto al criterio de aceptación: <explicación breve>.
- Incidencias encontradas (si las hubo): <ninguna o descripción honesta>.
````

---

## Lista de revisión de privacidad y seguridad (obligatoria antes de cada `git commit`)

- [ ] No aparecen contraseñas de `/etc/kolla/passwords.yml` ni de `admin-openrc.sh` / `clouds.yaml`.
- [ ] No aparecen tokens de Keystone (`X-Auth-Token` o salidas completas de `openstack token issue` sin redactar el campo `id`).
- [ ] No aparecen claves privadas SSH.
- [ ] No aparecen nombres reales completos, correos electrónicos personales, nombres de usuario de Windows, modelos exactos de equipo/CPU ni direcciones IP públicas.
- [ ] Cualquier captura generada por script o sin depurar conserva el prefijo `local-` para que `.gitignore` la excluya hasta revisarla.
