administrador@lab-aio:~/lab-kvm-cirros$ sudo bash /home/administrador/03-preflight-kolla.sh --phase pre --node lab-aio
[sudo] password for administrador:
Preflight Kolla-Ansible (fase: pre · nodo: lab-aio · modo: SOLO LECTURA)

=== Paquetes dbus instalados ===
$ dpkg-query -W -f=${Package}\t${Version}\t${Status}\n dbus dbus-daemon dbus-user-session
dbus    1.14.10-4ubuntu4.2      install ok installed
dbus-daemon     1.14.10-4ubuntu4.2      install ok installed
dbus-user-session       1.14.10-4ubuntu4.2      install ok installed
[exit=0]

=== Estado systemd de dbus (is-enabled) ===
$ systemctl is-enabled dbus
static
[exit=0]

=== Estado systemd de dbus (is-active) ===
$ systemctl is-active dbus
active
[exit=0]

=== Resumen de servicio dbus ===
$ systemctl status dbus --no-pager --lines=5
● dbus.service - D-Bus System Message Bus
     Loaded: loaded (/usr/lib/systemd/system/dbus.service; static)
     Active: active (running) since Fri 2026-12-25 17:48:36 UTC; 1h 15min ago
TriggeredBy: ● dbus.socket
       Docs: man:dbus-daemon(1)
   Main PID: 914 (dbus-daemon)
      Tasks: 1 (limit: 38451)
     Memory: 2.1M (peak: 2.5M)
        CPU: 167ms
     CGroup: /system.slice/dbus.service
             └─914 @dbus-daemon --system --address=systemd: --nofork --nopidfile --systemd-activation --syslog-only

Dec 25 17:48:36 lab-aio dbus-daemon[914]: [system] Successfully activated service 'org.freedesktop.timedate1'
Dec 25 18:36:51 lab-aio dbus-daemon[914]: [system] Activating via systemd: service name='org.freedesktop.fwupd' unit='fwupd.service' requested by ':1.16' (uid=990 pid=1337 comm="/usr/bin/fwupdmgr refresh" label="unconfined")
Dec 25 18:36:51 lab-aio dbus-daemon[914]: [system] Successfully activated service 'org.freedesktop.fwupd'
Dec 25 19:00:53 lab-aio dbus-daemon[914]: [system] Activating via systemd: service name='org.freedesktop.timedate1' unit='dbus-org.freedesktop.timedate1.service' requested by ':1.24' (uid=0 pid=1674 comm="/usr/lib/snapd/snapd" label="unconfined")
Dec 25 19:00:53 lab-aio dbus-daemon[914]: [system] Successfully activated service 'org.freedesktop.timedate1'
[exit=0]

=== Conectividad del bus del sistema (busctl) ===
$ busctl --system list --no-pager | sed -n '1,15p'
NAME                           PID PROCESS         USER            CONNECTION    UNIT                        SESSION DESCRIPTION
:1.0                           833 systemd-resolve systemd-resolve :1.0          systemd-resolved.service    -       -
:1.1                           778 systemd-network systemd-network :1.1          systemd-networkd.service    -       -
:1.10                          987 unattended-upgr root            :1.10         unattended-upgrades.service -       -
:1.15                         1144 systemd         administrador   :1.15         user@1000.service           -       -
:1.2                             1 systemd         root            :1.2          init.scope                  -       -
:1.26                         1790 busctl          root            :1.26         session-1.scope             1       -
:1.3                           928 udisksd         root            :1.3          udisks2.service             -       -
:1.4                           927 systemd-logind  root            :1.4          systemd-logind.service      -       -
:1.5                           921 polkitd         polkitd         :1.5          polkit.service              -       -
:1.6                          1005 ModemManager    root            :1.6          ModemManager.service        -       -
:1.8                           920 networkd-dispat root            :1.8          networkd-dispatcher.service -       -
com.ubuntu.SoftwareProperties    - -               -               (activatable) -                           -       -
io.netplan.Netplan               - -               -               (activatable) -                           -       -
org.freedesktop.DBus             1 systemd         root            -             init.scope                  -       -
[exit=0]

=== Paquetes Docker / containerd / Podman presentes en APT ===
$ dpkg-query -W -f=${Package}\t${Version}\t${Status}\n docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc docker-ce docker-ce-cli containerd.io podman
dpkg-query: no packages found matching docker.io
dpkg-query: no packages found matching docker-doc
dpkg-query: no packages found matching docker-compose
dpkg-query: no packages found matching docker-compose-v2
dpkg-query: no packages found matching podman-docker
dpkg-query: no packages found matching containerd
dpkg-query: no packages found matching runc
dpkg-query: no packages found matching docker-ce
dpkg-query: no packages found matching docker-ce-cli
dpkg-query: no packages found matching containerd.io
dpkg-query: no packages found matching podman
[exit=1]

=== Paquetes Snap relacionados con contenedores ===
$ snap list 2>&1 | grep -Ei 'Name|docker|podman|lxd' || true
[exit=0]

=== Fuentes APT actuales (/etc/apt/sources.list.d) ===
$ ls -la /etc/apt/sources.list.d/
total 12
drwxr-xr-x 2 root root 4096 Dec 15 12:58 .
drwxr-xr-x 8 root root 4096 Dec 15 12:58 ..
-rw-r--r-- 1 root root 2988 Dec 23 10:32 ubuntu.sources
[exit=0]

=== /etc/docker ===
El directorio /etc/docker no existe todavía (esperado antes de bootstrap-servers).

=== Binario docker ===
docker no está instalado todavía (esperado antes de bootstrap-servers).

Informe local generado (excluido por .gitignore): /home/administrador/lab-kvm-cirros/local-2026-12-25_19-04-27_m2-2-paso7-5_preflight-dbus-docker-pre_lab-aio.md
Revisa privacidad y completa la interpretación antes de renombrarlo sin el prefijo local-.

Segunda corrida despues de ejecutar el playbook bootstrap-servers

(venv-kolla) administrador@lab-aio:~$ sudo systemctl is-enabled docker
enabled
(venv-kolla) administrador@lab-aio:~$ sudo systemctl is-active docker
active
(venv-kolla) administrador@lab-aio:~$ sudo cat /etc/docker/daemon.json
{
    "bridge": "none",
    "ip-forward": false,
    "iptables": false,
    "log-opts": {
        "max-file": "5",
        "max-size": "50m"
    }
}(venv-kolla) administrador@lab-aio:~$ sudo docker info
Client: Docker Engine - Community
 Version:    29.10.2
 Context:    default
 Debug Mode: false
 Plugins:
  buildx: Docker Buildx (Docker Inc.)
    Version:  v0.39.1
    Path:     /usr/libexec/docker/cli-plugins/docker-buildx
  compose: Docker Compose (Docker Inc.)
    Version:  v5.8.1
    Path:     /usr/libexec/docker/cli-plugins/docker-compose

Server:
 Containers: 0
  Running: 0
  Paused: 0
  Stopped: 0
 Images: 0
 Server Version: 29.10.2
 Storage Driver: overlayfs
  driver-type: io.containerd.snapshotter.v1
 Logging Driver: json-file
 Cgroup Driver: systemd
 Cgroup Version: 2
 Plugins:
  Volume: local
  Network: bridge host ipvlan macvlan null overlay
  Log: awslogs fluentd gcplogs gelf journald json-file local splunk syslog
 CDI spec directories:
  /etc/cdi
  /var/run/cdi
 Swarm: inactive
 Runtimes: runc io.containerd.runc.v2
 Default Runtime: runc
 Init Binary: docker-init
 containerd version: 4c315d1b6e22360ebab31214e9e4302f503988df
 runc version: v1.5.3-0-g46365c62
 init version: de40ad0
 Security Options:
  apparmor
   Profile: default
  seccomp
   Profile: builtin
  cgroupns
 Kernel Version: 6.8.0-163-generic
 Operating System: Ubuntu 24.04.5 LTS
 OSType: linux
 Architecture: x86_64
 CPUs: 10
 Total Memory: 31.34GiB
 Name: lab-aio
 ID: 53d11b46-5ddb-40fa-8522-6674aad53a5f
 Docker Root Dir: /var/lib/docker
 Debug Mode: false
 Experimental: false
 Insecure Registries:
  127.0.0.0/8
  ::1/128
 Live Restore Enabled: false
 Firewall Backend: iptables
  EnableUserlandProxy: true
  UserlandProxyPath: /usr/bin/docker-proxy

WARNING: IPv4 forwarding is disabled
(venv-kolla) administrador@lab-aio:~$ sudo ./03-preflight-kolla.sh --phase post --node lab-aio
Preflight Kolla-Ansible (fase: post · nodo: lab-aio · modo: SOLO LECTURA)

=== Paquetes dbus instalados ===
$ dpkg-query -W -f=${Package}\t${Version}\t${Status}\n dbus dbus-daemon dbus-user-session
dbus    1.14.10-4ubuntu4.2      install ok installed
dbus-daemon     1.14.10-4ubuntu4.2      install ok installed
dbus-user-session       1.14.10-4ubuntu4.2      install ok installed
[exit=0]

=== Estado systemd de dbus (is-enabled) ===
$ systemctl is-enabled dbus
static
[exit=0]

=== Estado systemd de dbus (is-active) ===
$ systemctl is-active dbus
active
[exit=0]

=== Resumen de servicio dbus ===
$ systemctl status dbus --no-pager --lines=5
● dbus.service - D-Bus System Message Bus
     Loaded: loaded (/usr/lib/systemd/system/dbus.service; static)
     Active: active (running) since Fri 2026-12-25 17:48:36 UTC; 1h 31min ago
TriggeredBy: ● dbus.socket
       Docs: man:dbus-daemon(1)
   Main PID: 914 (dbus-daemon)
      Tasks: 1 (limit: 38451)
     Memory: 2.2M (peak: 2.9M)
        CPU: 523ms
     CGroup: /system.slice/dbus.service
             └─914 @dbus-daemon --system --address=systemd: --nofork --nopidfile --systemd-activation --syslog-only

Dec 25 19:13:29 lab-aio dbus-daemon[914]: [system] Successfully activated service 'org.freedesktop.PackageKit'
Dec 25 19:13:57 lab-aio dbus-daemon[914]: [system] Activating via systemd: service name='org.freedesktop.fwupd' unit='fwupd.service' requested by ':1.36' (uid=990 pid=7369 comm="/usr/bin/fwupdmgr refresh" label="unconfined")
Dec 25 19:13:57 lab-aio dbus-daemon[914]: [system] Successfully activated service 'org.freedesktop.fwupd'
Dec 25 19:16:36 lab-aio dbus-daemon[914]: [system] Activating via systemd: service name='org.freedesktop.timedate1' unit='dbus-org.freedesktop.timedate1.service' requested by ':1.46' (uid=0 pid=8594 comm="/usr/lib/snapd/snapd" label="unconfined")
Dec 25 19:16:36 lab-aio dbus-daemon[914]: [system] Successfully activated service 'org.freedesktop.timedate1'
[exit=0]

=== Conectividad del bus del sistema (busctl) ===
$ busctl --system list --no-pager | sed -n '1,15p'
NAME                           PID PROCESS         USER            CONNECTION    UNIT                        SESSION DESCRIPTION
:1.0                           833 systemd-resolve systemd-resolve :1.0          systemd-resolved.service    -       -
:1.1                           778 systemd-network systemd-network :1.1          systemd-networkd.service    -       -
:1.10                          987 unattended-upgr root            :1.10         unattended-upgrades.service -       -
:1.15                         1144 systemd         administrador   :1.15         user@1000.service           -       -
:1.2                             1 systemd         root            :1.2          init.scope                  -       -
:1.3                           928 udisksd         root            :1.3          udisks2.service             -       -
:1.4                           927 systemd-logind  root            :1.4          systemd-logind.service      -       -
:1.41                         7732 dockerd         root            :1.41         docker.service              -       -
:1.48                         8783 busctl          root            :1.48         session-1.scope             1       -
:1.5                           921 polkitd         polkitd         :1.5          polkit.service              -       -
:1.6                          1005 ModemManager    root            :1.6          ModemManager.service        -       -
:1.8                           920 networkd-dispat root            :1.8          networkd-dispatcher.service -       -
com.ubuntu.SoftwareProperties    - -               -               (activatable) -                           -       -
io.netplan.Netplan               - -               -               (activatable) -                           -       -
[exit=0]

=== Versión de Docker instalada ===
$ docker --version
Docker version 29.10.2, build 57d3ebd
[exit=0]

=== Servicio docker (is-enabled) ===
$ systemctl is-enabled docker
enabled
[exit=0]

=== Servicio docker (is-active) ===
$ systemctl is-active docker
active
[exit=0]

=== Resumen de servicio docker ===
$ systemctl status docker --no-pager --lines=8
● docker.service - Docker Application Container Engine
     Loaded: loaded (/usr/lib/systemd/system/docker.service; enabled; preset: enabled)
     Active: active (running) since Fri 2026-12-25 19:14:03 UTC; 6min ago
TriggeredBy: ● docker.socket
       Docs: https://docs.docker.com
   Main PID: 7732 (dockerd)
      Tasks: 15
     Memory: 30.3M (peak: 33.5M)
        CPU: 405ms
     CGroup: /system.slice/docker.service
             └─7732 /usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock

Dec 25 19:14:02 lab-aio dockerd[7732]: time="2026-12-25T19:14:02.942146108Z" level=info msg="Loading containers: done."
Dec 25 19:14:02 lab-aio dockerd[7732]: time="2026-12-25T19:14:02.948688215Z" level=warning msg="WARNING: IPv4 forwarding is disabled"
Dec 25 19:14:02 lab-aio dockerd[7732]: time="2026-12-25T19:14:02.948730123Z" level=info msg="Docker daemon" commit=d47b472 containerd-snapshotter=true storage-driver=overlayfs version=29.10.2
Dec 25 19:14:02 lab-aio dockerd[7732]: time="2026-12-25T19:14:02.948813779Z" level=info msg="Initializing buildkit"
Dec 25 19:14:03 lab-aio dockerd[7732]: time="2026-12-25T19:14:03.112446147Z" level=info msg="Completed buildkit initialization"
Dec 25 19:14:03 lab-aio dockerd[7732]: time="2026-12-25T19:14:03.116484480Z" level=info msg="Daemon has completed initialization"
Dec 25 19:14:03 lab-aio dockerd[7732]: time="2026-12-25T19:14:03.116616516Z" level=info msg="API listen on /run/docker.sock"
Dec 25 19:14:03 lab-aio systemd[1]: Started docker.service - Docker Application Container Engine.
[exit=0]

=== Repositorio APT de Docker configurado por bootstrap-servers ===
$ cat /etc/apt/sources.list.d/docker.sources
# Ansible managed

Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: noble
Components: stable
Signed-by: /etc/apt/keyrings/docker.asc
[exit=0]

=== Configuración /etc/docker/daemon.json (enmascarando secretos si existieran) ===
$ sed -E s/("(password|token|auth|secret|http-proxy|https-proxy)"[[:space:]]*:[[:space:]]*)"[^"]*"/\1"[valor enmascarado por el script]"/gi /etc/docker/daemon.json
{
    "bridge": "none",
    "ip-forward": false,
    "iptables": false,
    "log-opts": {
        "max-file": "5",
        "max-size": "50m"
    }
}[exit=0]

=== Resumen clave de docker info (versión, cgroup driver, storage driver) ===
$ docker info --format ServerVersion={{.ServerVersion}} | CgroupDriver={{.CgroupDriver}} | CgroupVersion={{.CgroupVersion}} | StorageDriver={{.Driver}} | DockerRootDir={{.DockerRootDir}} | OSType={{.OSType}} | Arch={{.Architecture}}
ServerVersion=29.10.2 | CgroupDriver=systemd | CgroupVersion=2 | StorageDriver=overlayfs | DockerRootDir=/var/lib/docker | OSType=linux | Arch=x86_64
[exit=0]

=== Recordatorio (fuera del alcance solo lectura de este script) ===
Ejecuta aparte la prueba de contenedor mínimo (M2-2 Paso 7.5):
  sudo docker run --rm --network none hello-world

Informe local generado (excluido por .gitignore): /home/administrador/local-2026-12-25_19-20-13_m2-2-paso7-5_preflight-dbus-docker-post_lab-aio.md
Revisa privacidad y completa la interpretación antes de renombrarlo sin el prefijo local-.

(venv-kolla) administrador@lab-aio:~$ sysctl net.ipv4.ip_forward
net.ipv4.ip_forward = 0
(venv-kolla) administrador@lab-aio:~$ grep -Rns 'net.ipv4.ip_forward' \
  /etc/sysctl.conf /etc/sysctl.d/ 2>/dev/null
/etc/sysctl.conf:28:#net.ipv4.ip_forward=1
/etc/sysctl.d/99-sysctl.conf:28:#net.ipv4.ip_forward=1
(venv-kolla) administrador@lab-aio:~$ sudo docker run --rm --network none hello-world
Unable to find image 'hello-world:latest' locally
latest: Pulling from library/hello-world
4f55086f7dd0: Pull complete
d5e71e642bf5: Download complete
Digest: sha256:8c1bdbe92e92a6c632bd8ece95b3547a40c7607df1e44fd91f649a030a4abdd1
Status: Downloaded newer image for hello-world:latest

Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/