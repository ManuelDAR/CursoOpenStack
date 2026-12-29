# Evidencia: M2-2 Paso 2 · Hostname, `/etc/hosts` y sincronización NTP con `chrony` (`lab-aio`)

| Campo | Valor |
|---|---|
| **Fecha** | 2026-12-23 |
| **Nodo / Entorno** | `lab-aio` (Perfil A; el prompt aún muestra el hostname inicial `00-os-ubuntuserver2404-aio` porque la sesión de shell no se había reiniciado tras `hostnamectl`) · ejecutado sobre host de laboratorio (Intel) |
| **Módulo / Laboratorio** | [M2-2 · Paso 2](../../docs/02-laboratorio/m2-2-aio-hyperv.md#paso-2--usuario-no-root-ssh-por-clave-nombre-de-host-y-ntp) |
| **Usuario / Privilegios** | `administrador` (`sudo`) |
| **Comando(s)** | `sudo hostnamectl set-hostname lab-aio`, `cat /etc/hosts`, `sudo nano /etc/hosts`, `sudo apt update && sudo apt install -y chrony`, `sudo systemctl enable --now chrony`, `chronyc tracking`, `chronyc sources -v` |
| **Versión relevante** | Ubuntu 24.04.5 LTS (`noble`) · `chrony 4.5-1ubuntu4.2` |

## Salida real (sin editar)

```text
administrador@00-os-ubuntuserver2404-aio:~$ sudo hostnamectl set-hostname lab-aio
administrador@00-os-ubuntuserver2404-aio:~$ grep -E '172\.16\.10\.2|lab-aio' /etc/hosts
administrador@00-os-ubuntuserver2404-aio:~$ cat /etc/hosts
127.0.0.1 localhost

# The following lines are desirable for IPv6 capable hosts
::1 ip6-localhost ip6-loopback
fe00::0 ip6-localnet
ff00::0 ip6-mcastprefix
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
ff02::3 ip6-allhosts
administrador@00-os-ubuntuserver2404-aio:~$ nano /etc/hosts
administrador@00-os-ubuntuserver2404-aio:~$ sudo nano /etc/hosts
administrador@00-os-ubuntuserver2404-aio:~$ cat /etc/hosts
127.0.0.1 localhost

172.16.10.2 lab-aio

# The following lines are desirable for IPv6 capable hosts
::1 ip6-localhost ip6-loopback
fe00::0 ip6-localnet
ff00::0 ip6-mcastprefix
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
ff02::3 ip6-allhosts
administrador@00-os-ubuntuserver2404-aio:~$ sudo apt update && sudo apt install -y chrony
Hit:1 http://archive.ubuntu.com/ubuntu noble InRelease
Hit:2 http://security.ubuntu.com/ubuntu noble-security InRelease
Hit:3 http://archive.ubuntu.com/ubuntu noble-updates InRelease
Hit:4 http://archive.ubuntu.com/ubuntu noble-backports InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following additional packages will be installed:
  tzdata-legacy
The following packages will be REMOVED:
  systemd-timesyncd
The following NEW packages will be installed:
  chrony tzdata-legacy
0 upgraded, 2 newly installed, 1 to remove and 0 not upgraded.
Need to get 412 kB of archives.
After this operation, 1626 kB of additional disk space will be used.
Get:1 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 tzdata-legacy all 2026f-0ubuntu0.24.04.1 [95.3 kB]
Get:2 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 chrony amd64 4.5-1ubuntu4.2 [316 kB]
Fetched 412 kB in 1s (755 kB/s)
(Reading database ... 106774 files and directories currently installed.)
Removing systemd-timesyncd (255.4-1ubuntu8.19) ...
Selecting previously unselected package tzdata-legacy.
(Reading database ... 106758 files and directories currently installed.)
Preparing to unpack .../tzdata-legacy_2026f-0ubuntu0.24.04.1_all.deb ...
Unpacking tzdata-legacy (2026f-0ubuntu0.24.04.1) ...
Selecting previously unselected package chrony.
Preparing to unpack .../chrony_4.5-1ubuntu4.2_amd64.deb ...
Unpacking chrony (4.5-1ubuntu4.2) ...
Setting up tzdata-legacy (2026f-0ubuntu0.24.04.1) ...
Setting up chrony (4.5-1ubuntu4.2) ...

Creating config file /etc/chrony/chrony.conf with new version

Creating config file /etc/chrony/chrony.keys with new version
dpkg-statoverride: warning: --update given but /var/log/chrony does not exist
Created symlink /etc/systemd/system/chronyd.service → /usr/lib/systemd/system/chrony.service.
Created symlink /etc/systemd/system/multi-user.target.wants/chrony.service → /usr/lib/systemd/system/chrony.service.
Processing triggers for dbus (1.14.10-4ubuntu4.2) ...
Processing triggers for man-db (2.12.0-4build2) ...
Scanning processes...
Scanning linux images...

Running kernel seems to be up-to-date.

No services need to be restarted.

No containers need to be restarted.

No user sessions are running outdated binaries.

No VM guests are running outdated hypervisor (qemu) binaries on this host.
administrador@00-os-ubuntuserver2404-aio:~$ sudo systemctl enable --now chrony
Synchronizing state of chrony.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable chrony
administrador@00-os-ubuntuserver2404-aio:~$ chronyc tracking
Reference ID    : 5BBD5B9D (alphyn.canonical.com)
Stratum         : 3
Ref time (UTC)  : Wed Dec 23 17:11:18 2026
System time     : 0.000295438 seconds fast of NTP time
Last offset     : +0.000307124 seconds
RMS offset      : 0.000307124 seconds
Frequency       : 3.901 ppm slow
Residual freq   : +59.778 ppm
Skew            : 1000000.000 ppm
Root delay      : 0.105536975 seconds
Root dispersion : 2.032427311 seconds
Update interval : 2.0 seconds
Leap status     : Normal
administrador@00-os-ubuntuserver2404-aio:~$ chronyc sources -v

  .-- Source mode  '^' = server, '=' = peer, '#' = local clock.
 / .- Source state '*' = current best, '+' = combined, '-' = not combined,
| /             'x' = may be in error, '~' = too variable, '?' = unusable.
||                                                 .- xxxx [ yyyy ] +/- zzzz
||      Reachability register (octal) -.           |  xxxx = adjusted offset,
||      Log2(Polling interval) --.      |          |  yyyy = measured offset,
||                                \     |          |  zzzz = estimated error.
||                                 |    |           \
MS Name/IP address         Stratum Poll Reach LastRx Last sample
===============================================================================
^+ prod-ntp-5.ntp4.ps5.cano>     2   6    17    12  -2506us[-2199us] +/-   68ms
^+ prod-ntp-3.ntp1.ps5.cano>     2   6    17    11  -1921us[-1614us] +/-   68ms
^+ prod-ntp-4.ntp4.ps5.cano>     2   6    17    12  -2409us[-2102us] +/-   68ms
^* alphyn.canonical.com          2   6    17    11   -881us[ -574us] +/-   54ms
^+ speedtest.broadbandcancu>     2   6    17    13  +6632us[+6939us] +/-   60ms
^+ tango.astrosen.unam.mx        2   6    17    12  +2032us[+2339us] +/-   55ms
^+ 47.87.56.150                  3   6    17    12  -2556us[-2248us] +/-  107ms
```

> Nota de deduplicación: las comprobaciones de KVM (`lscpu`, `grep`, `ls /dev/kvm`, `kvm-ok`) que aparecían repetidas al final de la captura original se conservan en su evidencia dedicada (que además incluye `lsmod`): [`2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`](2026-12-23_m2-1-01_kvm-anidado_lab-aio.md).

## Interpretación y comprobación

- **Hostname y `/etc/hosts`:** `hostnamectl set-hostname lab-aio` fijó el nombre de host del sistema (el prompt de la sesión en curso conserva el nombre anterior `00-os-ubuntuserver2404-aio` hasta abrir nueva sesión o reiniciar). Tras un primer intento con `nano /etc/hosts` sin `sudo` (conservado íntegro en la salida), se editó con `sudo nano /etc/hosts` añadiendo `172.16.10.2 lab-aio`.
- **Instalación y estado de `chrony`:** `chrony` (`4.5-1ubuntu4.2`) sustituyó automáticamente a `systemd-timesyncd`, quedó habilitado y activo, y seleccionó como referencia principal `alphyn.canonical.com` (stratum 2; sistema en stratum 3; desplazamiento inicial `+0.3 ms`).
- **Observación sobre `Skew: 1000000.000 ppm`:** es **normal** justo al arrancar `chrony`, porque todavía no dispone de suficientes muestras consecutivas para estimar el error de deriva del reloj. **Acción pendiente:** tomar una segunda captura de `chronyc tracking` y `chronyc sources -v` pasados unos minutos (o tras reinicio) para confirmar el *skew* estabilizado y la baja dispersión raíz.
- **Pendiente del Paso 2 (evidencia retroactiva):** comprobación de endurecimiento SSH solo por clave (`sudo sshd -T`).
