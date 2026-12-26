# Evidencia: M2-2 Paso 1 · Sistema operativo, red, conectividad y discos (`lab-aio`)

| Campo | Valor |
|---|---|
| **Fecha** | 2026-12-23 |
| **Nodo / Entorno** | `lab-aio` (Perfil A; el prompt muestra el hostname inicial `00-os-ubuntuserver2404-aio` antes de ejecutar `hostnamectl` en el Paso 2) · ejecutado sobre host de laboratorio (Intel) |
| **Módulo / Laboratorio** | [M2-2 · Paso 1](../../docs/02-laboratorio/m2-2-aio-hyperv.md#paso-1--instalación-del-sistema-operativo-y-comprobación-de-red) |
| **Usuario / Privilegios** | `administrador` (estándar) |
| **Comando(s)** | `lsb_release -a`, `ip -br addr`, `ip route`, `ping -c 3 172.16.10.1`, `ping -c 3 google.com`, `lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINT` |
| **Versión relevante** | Ubuntu 24.04.5 LTS (`noble`, imagen cloud con `cloudimg-rootfs` y `CIDATA`) |

## Salida real (sin editar)

```text
administrador@00-os-ubuntuserver2404-aio:~$ lsb_release -a
No LSB modules are available.
Distributor ID: Ubuntu
Description:    Ubuntu 24.04.5 LTS
Release:        24.04
Codename:       noble
administrador@00-os-ubuntuserver2404-aio:~$ ip -br addr
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UP             172.16.10.2/24 fe80::215:5dff:fe00:e103/64
eth1             UP             fe80::215:5dff:fe00:e104/64
administrador@00-os-ubuntuserver2404-aio:~$ ip route
default via 172.16.10.1 dev eth0 proto static
172.16.10.0/24 dev eth0 proto kernel scope link src 172.16.10.2
administrador@00-os-ubuntuserver2404-aio:~$ ping -c 3 172.16.10.1
PING 172.16.10.1 (172.16.10.1) 56(84) bytes of data.

--- 172.16.10.1 ping statistics ---
3 packets transmitted, 0 received, 100% packet loss, time 2051ms

administrador@00-os-ubuntuserver2404-aio:~$ ping -c 3 google.com
PING google.com (192.178.52.142) 56(84) bytes of data.
64 bytes from tzqroa-aa-in-f14.1e100.net (192.178.52.142): icmp_seq=1 ttl=116 time=8.75 ms
64 bytes from tzqroa-aa-in-f14.1e100.net (192.178.52.142): icmp_seq=2 ttl=116 time=8.67 ms
64 bytes from tzqroa-aa-in-f14.1e100.net (192.178.52.142): icmp_seq=3 ttl=116 time=8.24 ms

--- google.com ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2003ms
rtt min/avg/max/mdev = 8.237/8.551/8.752/0.225 ms
administrador@00-os-ubuntuserver2404-aio:~$ lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINT
NAME     SIZE TYPE FSTYPE  LABEL           MOUNTPOIN
sda       64G disk
├─sda1    63G part ext4    cloudimg-rootfs /
├─sda14    4M part
├─sda15  106M part vfat    UEFI            /boot/efi
└─sda16  913M part ext4    BOOT            /boot
sdb      256G disk
sdc      256G disk
sdd      256G disk
sde      256G disk
sr0       64K rom  iso9660 CIDATA
```

## Interpretación y comprobación

- **Sistema operativo:** Ubuntu 24.04.5 LTS (`noble`), soportado en la matriz oficial de Kolla-Ansible 2024.1. Las etiquetas `cloudimg-rootfs` en `sda1` y `CIDATA` en `sr0` confirman despliegue mediante **imagen cloud (`cloud-init`)**.
- **Interfaces de red:** `eth0` (`lab-mgmt`) está `UP` con `172.16.10.2/24` y ruta por defecto `via 172.16.10.1`; `eth1` (`lab-provider`) está `UP` sin dirección IPv4 asignada (correcto para `br-ex`).
- **Ping a la puerta de enlace frente a salida a Internet:** `ping -c 3 172.16.10.1` devuelve `100 % packet loss`, pero **el acceso a Internet y la resolución DNS funcionan correctamente**, como demostró el autor inmediatamente con `ping -c 3 google.com` (`0 % packet loss`, RTT ~8.5 ms).
  - **Causa más probable (⚠️ no confirmada en el host todavía):** el cortafuegos de Windows bloquea de forma predeterminada las peticiones entrantes ICMP Echo Request en el adaptador `vEthernet (lab-mgmt)` mientras permite el reenvío NAT del tráfico saliente.
  - **Comprobación opcional (solo lectura, PowerShell administrador en el host Windows):**
    `Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction` y
    `Get-NetFirewallRule -DisplayName "*Echo*" | Select-Object Name, DisplayName, Enabled, Profile, Action`.
- **Discos disponibles:** `sda` (SO, 64G), `sdb` (Cinder LVM, 256G) y tres discos dedicados `sdc`, `sdd`, `sde` (Swift XFS, 256G cada uno).
