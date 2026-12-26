# Evidencia: M2-2 Paso 4 · Entorno virtual, Ansible, Kolla-Ansible y OpenStackClient (`lab-aio`)

| Campo | Valor |
|---|---|
| **Fecha** | 2026-12-23 |
| **Nodo / Entorno** | `lab-aio` (Perfil A) · ejecutado sobre host de laboratorio (Intel) |
| **Módulo / Laboratorio** | [M2-2 · Paso 4](../../docs/02-laboratorio/m2-2-aio-hyperv.md#paso-4--entorno-virtual-ansible-y-kolla-ansible-unmaintained20241) |
| **Usuario / Privilegios** | `administrador` (`sudo` para paquetes `apt` y `/etc/kolla`, usuario estándar en `~/venv-kolla`) |
| **Comando(s)** | `apt install` dependencias, `python3 -m venv ~/venv-kolla`, `pip install ansible-core`, `kolla-ansible@unmaintained/2024.1`, `python-openstackclient` con `upper-constraints`, `kolla-ansible install-deps`, copia de `/etc/kolla/*` y `~/all-in-one`, comprobación `--version` |
| **Versión relevante** | `kolla-ansible 18.8.1` (`18.8.1.dev21`, commit `a8be33be`), `ansible [core 2.16.20]`, `Python 3.12.3`, `openstack 6.6.1`, `openstack.kolla:1.0.0` |

## Salida real (sin editar)

```text
administrador@lab-aio:~$ sudo apt update
Hit:1 http://archive.ubuntu.com/ubuntu noble InRelease
Hit:2 http://security.ubuntu.com/ubuntu noble-security InRelease
Get:3 http://archive.ubuntu.com/ubuntu noble-updates InRelease [126 kB]
Hit:4 http://archive.ubuntu.com/ubuntu noble-backports InRelease
Get:5 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 Packages [1597 kB]
Get:6 http://archive.ubuntu.com/ubuntu noble-updates/universe amd64 Packages [1760 kB]
Fetched 3483 kB in 3s (1331 kB/s)
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.
administrador@lab-aio:~$ sudo apt install -y git python3-dev libffi-dev gcc libssl-dev python3-venv lvm2 parted xfsprogs
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
git is already the newest version (1:2.43.0-1ubuntu7.5).
git set to manually installed.
lvm2 is already the newest version (2.03.16-3ubuntu3.2).
lvm2 set to manually installed.
parted is already the newest version (3.6-4ubuntu0.1).
parted set to manually installed.
xfsprogs is already the newest version (6.6.0-1ubuntu2.1).
xfsprogs set to manually installed.
The following additional packages will be installed:
  binutils binutils-common binutils-x86-64-linux-gnu cpp cpp-13 cpp-13-x86-64-linux-gnu
  cpp-x86-64-linux-gnu gcc-13 gcc-13-base gcc-13-x86-64-linux-gnu gcc-x86-64-linux-gnu
  javascript-common libasan8 libatomic1 libbinutils libcc1-0 libctf-nobfd0 libctf0 libexpat1-dev
  libgcc-13-dev libgomp1 libgprofng0 libhwasan0 libisl23 libitm1 libjs-jquery libjs-sphinxdoc
  libjs-underscore liblsan0 libmpc3 libpython3-dev libpython3.12-dev libquadmath0 libsframe1
  libtsan2 libubsan1 python3-pip-whl python3-setuptools-whl python3.12-dev python3.12-venv
  zlib1g-dev
Suggested packages:
  binutils-doc gprofng-gui cpp-doc gcc-13-locales cpp-13-doc gcc-multilib make autoconf automake
  libtool flex bison gdb gcc-doc gcc-13-multilib gcc-13-doc gdb-x86-64-linux-gnu apache2 | lighttpd
  | httpd libssl-doc
The following NEW packages will be installed:
  binutils binutils-common binutils-x86-64-linux-gnu cpp cpp-13 cpp-13-x86-64-linux-gnu
  cpp-x86-64-linux-gnu gcc gcc-13 gcc-13-base gcc-13-x86-64-linux-gnu gcc-x86-64-linux-gnu
  javascript-common libasan8 libatomic1 libbinutils libcc1-0 libctf-nobfd0 libctf0 libexpat1-dev
  libffi-dev libgcc-13-dev libgomp1 libgprofng0 libhwasan0 libisl23 libitm1 libjs-jquery
  libjs-sphinxdoc libjs-underscore liblsan0 libmpc3 libpython3-dev libpython3.12-dev libquadmath0
  libsframe1 libssl-dev libtsan2 libubsan1 python3-dev python3-pip-whl python3-setuptools-whl
  python3-venv python3.12-dev python3.12-venv zlib1g-dev
0 upgraded, 46 newly installed, 0 to remove and 0 not upgraded.
Need to get 63.3 MB of archives.
After this operation, 217 MB of additional disk space will be used.
Get:1 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 binutils-common amd64 2.42-4ubuntu2.12 [241 kB]
Get:2 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libsframe1 amd64 2.42-4ubuntu2.12 [16.6 kB]
Get:3 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libbinutils amd64 2.42-4ubuntu2.12 [578 kB]
Get:4 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libctf-nobfd0 amd64 2.42-4ubuntu2.12 [98.9 kB]
Get:5 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libctf0 amd64 2.42-4ubuntu2.12 [94.5 kB]
Get:6 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libgprofng0 amd64 2.42-4ubuntu2.12 [849 kB]
Get:7 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 binutils-x86-64-linux-gnu amd64 2.42-4ubuntu2.12 [2463 kB]
Get:8 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 binutils amd64 2.42-4ubuntu2.12 [18.1 kB]
Get:9 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 gcc-13-base amd64 13.3.0-6ubuntu2~24.04.2 [51.8 kB]
Get:10 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libisl23 amd64 0.26-3build1.1 [680 kB]
Get:11 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libmpc3 amd64 1.3.1-1build1.1 [54.6 kB]
Get:12 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 cpp-13-x86-64-linux-gnu amd64 13.3.0-6ubuntu2~24.04.2 [10.7 MB]
Get:13 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 cpp-13 amd64 13.3.0-6ubuntu2~24.04.2 [1042 B]
Get:14 http://archive.ubuntu.com/ubuntu noble/main amd64 cpp-x86-64-linux-gnu amd64 4:13.2.0-7ubuntu1 [5326 B]
Get:15 http://archive.ubuntu.com/ubuntu noble/main amd64 cpp amd64 4:13.2.0-7ubuntu1 [22.4 kB]
Get:16 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libcc1-0 amd64 14.2.0-4ubuntu2~24.04.2 [48.1 kB]
Get:17 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libgomp1 amd64 14.2.0-4ubuntu2~24.04.2 [148 kB]
Get:18 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libitm1 amd64 14.2.0-4ubuntu2~24.04.2 [29.7 kB]
Get:19 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libatomic1 amd64 14.2.0-4ubuntu2~24.04.2 [10.5 kB]
Get:20 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libasan8 amd64 14.2.0-4ubuntu2~24.04.2 [3027 kB]
Get:21 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 liblsan0 amd64 14.2.0-4ubuntu2~24.04.2 [1322 kB]
Get:22 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libtsan2 amd64 14.2.0-4ubuntu2~24.04.2 [2772 kB]
Get:23 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libubsan1 amd64 14.2.0-4ubuntu2~24.04.2 [1184 kB]
Get:24 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libhwasan0 amd64 14.2.0-4ubuntu2~24.04.2 [1641 kB]
Get:25 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libquadmath0 amd64 14.2.0-4ubuntu2~24.04.2 [153 kB]
Get:26 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libgcc-13-dev amd64 13.3.0-6ubuntu2~24.04.2 [2681 kB]
Get:27 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 gcc-13-x86-64-linux-gnu amd64 13.3.0-6ubuntu2~24.04.2 [21.1 MB]
Get:28 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 gcc-13 amd64 13.3.0-6ubuntu2~24.04.2 [494 kB]
Get:29 http://archive.ubuntu.com/ubuntu noble/main amd64 gcc-x86-64-linux-gnu amd64 4:13.2.0-7ubuntu1 [1212 B]
Get:30 http://archive.ubuntu.com/ubuntu noble/main amd64 gcc amd64 4:13.2.0-7ubuntu1 [5018 B]
Get:31 http://archive.ubuntu.com/ubuntu noble/main amd64 javascript-common all 11+nmu1 [5936 B]
Get:32 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libexpat1-dev amd64 2.6.1-2ubuntu0.9 [153 kB]
Get:33 http://archive.ubuntu.com/ubuntu noble/main amd64 libjs-jquery all 3.6.1+dfsg+~3.5.14-1 [328 kB]
Get:34 http://archive.ubuntu.com/ubuntu noble/main amd64 libjs-underscore all 1.13.4~dfsg+~1.11.4-3 [118 kB]
Get:35 http://archive.ubuntu.com/ubuntu noble/main amd64 libjs-sphinxdoc all 7.2.6-6 [149 kB]
Get:36 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 zlib1g-dev amd64 1:1.3.dfsg-3.1ubuntu2.3 [894 kB]
Get:37 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libpython3.12-dev amd64 3.12.3-1ubuntu0.19 [5677 kB]
Get:38 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libpython3-dev amd64 3.12.3-0ubuntu2.1 [10.3 kB]
Get:39 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libssl-dev amd64 3.0.13-0ubuntu3.18 [2410 kB]
Get:40 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 python3.12-dev amd64 3.12.3-1ubuntu0.19 [498 kB]
Get:41 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 python3-dev amd64 3.12.3-0ubuntu2.1 [26.7 kB]
Get:42 http://archive.ubuntu.com/ubuntu noble-updates/universe amd64 python3-pip-whl all 24.0+dfsg-1ubuntu1.3 [1707 kB]
Get:43 http://archive.ubuntu.com/ubuntu noble-updates/universe amd64 python3-setuptools-whl all 68.1.2-2ubuntu1.3 [717 kB]
Get:44 http://archive.ubuntu.com/ubuntu noble-updates/universe amd64 python3.12-venv amd64 3.12.3-1ubuntu0.19 [5680 B]
Get:45 http://archive.ubuntu.com/ubuntu noble-updates/universe amd64 python3-venv amd64 3.12.3-0ubuntu2.1 [1032 B]
Get:46 http://archive.ubuntu.com/ubuntu noble/main amd64 libffi-dev amd64 3.4.6-1build1 [62.8 kB]
Fetched 63.3 MB in 2s (31.3 MB/s)
Extracting templates from packages: 100%
Selecting previously unselected package binutils-common:amd64.
(Reading database ... 107547 files and directories currently installed.)
Preparing to unpack .../00-binutils-common_2.42-4ubuntu2.12_amd64.deb ...
Unpacking binutils-common:amd64 (2.42-4ubuntu2.12) ...
Selecting previously unselected package libsframe1:amd64.
Preparing to unpack .../01-libsframe1_2.42-4ubuntu2.12_amd64.deb ...
Unpacking libsframe1:amd64 (2.42-4ubuntu2.12) ...
Selecting previously unselected package libbinutils:amd64.
Preparing to unpack .../02-libbinutils_2.42-4ubuntu2.12_amd64.deb ...
Unpacking libbinutils:amd64 (2.42-4ubuntu2.12) ...
Selecting previously unselected package libctf-nobfd0:amd64.
Preparing to unpack .../03-libctf-nobfd0_2.42-4ubuntu2.12_amd64.deb ...
Unpacking libctf-nobfd0:amd64 (2.42-4ubuntu2.12) ...
Selecting previously unselected package libctf0:amd64.
Preparing to unpack .../04-libctf0_2.42-4ubuntu2.12_amd64.deb ...
Unpacking libctf0:amd64 (2.42-4ubuntu2.12) ...
Selecting previously unselected package libgprofng0:amd64.
Preparing to unpack .../05-libgprofng0_2.42-4ubuntu2.12_amd64.deb ...
Unpacking libgprofng0:amd64 (2.42-4ubuntu2.12) ...
Selecting previously unselected package binutils-x86-64-linux-gnu.
Preparing to unpack .../06-binutils-x86-64-linux-gnu_2.42-4ubuntu2.12_amd64.deb ...
Unpacking binutils-x86-64-linux-gnu (2.42-4ubuntu2.12) ...
Selecting previously unselected package binutils.
Preparing to unpack .../07-binutils_2.42-4ubuntu2.12_amd64.deb ...
Unpacking binutils (2.42-4ubuntu2.12) ...
Selecting previously unselected package gcc-13-base:amd64.
Preparing to unpack .../08-gcc-13-base_13.3.0-6ubuntu2~24.04.2_amd64.deb ...
Unpacking gcc-13-base:amd64 (13.3.0-6ubuntu2~24.04.2) ...
Selecting previously unselected package libisl23:amd64.
Preparing to unpack .../09-libisl23_0.26-3build1.1_amd64.deb ...
Unpacking libisl23:amd64 (0.26-3build1.1) ...
Selecting previously unselected package libmpc3:amd64.
Preparing to unpack .../10-libmpc3_1.3.1-1build1.1_amd64.deb ...
Unpacking libmpc3:amd64 (1.3.1-1build1.1) ...
Selecting previously unselected package cpp-13-x86-64-linux-gnu.
Preparing to unpack .../11-cpp-13-x86-64-linux-gnu_13.3.0-6ubuntu2~24.04.2_amd64.deb ...
Unpacking cpp-13-x86-64-linux-gnu (13.3.0-6ubuntu2~24.04.2) ...
Selecting previously unselected package cpp-13.
Preparing to unpack .../12-cpp-13_13.3.0-6ubuntu2~24.04.2_amd64.deb ...
Unpacking cpp-13 (13.3.0-6ubuntu2~24.04.2) ...
Selecting previously unselected package cpp-x86-64-linux-gnu.
Preparing to unpack .../13-cpp-x86-64-linux-gnu_4%3a13.2.0-7ubuntu1_amd64.deb ...
Unpacking cpp-x86-64-linux-gnu (4:13.2.0-7ubuntu1) ...
Selecting previously unselected package cpp.
Preparing to unpack .../14-cpp_4%3a13.2.0-7ubuntu1_amd64.deb ...
Unpacking cpp (4:13.2.0-7ubuntu1) ...
Selecting previously unselected package libcc1-0:amd64.
Preparing to unpack .../15-libcc1-0_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libcc1-0:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libgomp1:amd64.
Preparing to unpack .../16-libgomp1_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libgomp1:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libitm1:amd64.
Preparing to unpack .../17-libitm1_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libitm1:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libatomic1:amd64.
Preparing to unpack .../18-libatomic1_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libatomic1:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libasan8:amd64.
Preparing to unpack .../19-libasan8_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libasan8:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package liblsan0:amd64.
Preparing to unpack .../20-liblsan0_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking liblsan0:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libtsan2:amd64.
Preparing to unpack .../21-libtsan2_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libtsan2:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libubsan1:amd64.
Preparing to unpack .../22-libubsan1_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libubsan1:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libhwasan0:amd64.
Preparing to unpack .../23-libhwasan0_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libhwasan0:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libquadmath0:amd64.
Preparing to unpack .../24-libquadmath0_14.2.0-4ubuntu2~24.04.2_amd64.deb ...
Unpacking libquadmath0:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Selecting previously unselected package libgcc-13-dev:amd64.
Preparing to unpack .../25-libgcc-13-dev_13.3.0-6ubuntu2~24.04.2_amd64.deb ...
Unpacking libgcc-13-dev:amd64 (13.3.0-6ubuntu2~24.04.2) ...
Selecting previously unselected package gcc-13-x86-64-linux-gnu.
Preparing to unpack .../26-gcc-13-x86-64-linux-gnu_13.3.0-6ubuntu2~24.04.2_amd64.deb ...
Unpacking gcc-13-x86-64-linux-gnu (13.3.0-6ubuntu2~24.04.2) ...
Selecting previously unselected package gcc-13.
Preparing to unpack .../27-gcc-13_13.3.0-6ubuntu2~24.04.2_amd64.deb ...
Unpacking gcc-13 (13.3.0-6ubuntu2~24.04.2) ...
Selecting previously unselected package gcc-x86-64-linux-gnu.
Preparing to unpack .../28-gcc-x86-64-linux-gnu_4%3a13.2.0-7ubuntu1_amd64.deb ...
Unpacking gcc-x86-64-linux-gnu (4:13.2.0-7ubuntu1) ...
Selecting previously unselected package gcc.
Preparing to unpack .../29-gcc_4%3a13.2.0-7ubuntu1_amd64.deb ...
Unpacking gcc (4:13.2.0-7ubuntu1) ...
Selecting previously unselected package javascript-common.
Preparing to unpack .../30-javascript-common_11+nmu1_all.deb ...
Unpacking javascript-common (11+nmu1) ...
Selecting previously unselected package libexpat1-dev:amd64.
Preparing to unpack .../31-libexpat1-dev_2.6.1-2ubuntu0.9_amd64.deb ...
Unpacking libexpat1-dev:amd64 (2.6.1-2ubuntu0.9) ...
Selecting previously unselected package libjs-jquery.
Preparing to unpack .../32-libjs-jquery_3.6.1+dfsg+~3.5.14-1_all.deb ...
Unpacking libjs-jquery (3.6.1+dfsg+~3.5.14-1) ...
Selecting previously unselected package libjs-underscore.
Preparing to unpack .../33-libjs-underscore_1.13.4~dfsg+~1.11.4-3_all.deb ...
Unpacking libjs-underscore (1.13.4~dfsg+~1.11.4-3) ...
Selecting previously unselected package libjs-sphinxdoc.
Preparing to unpack .../34-libjs-sphinxdoc_7.2.6-6_all.deb ...
Unpacking libjs-sphinxdoc (7.2.6-6) ...
Selecting previously unselected package zlib1g-dev:amd64.
Preparing to unpack .../35-zlib1g-dev_1%3a1.3.dfsg-3.1ubuntu2.3_amd64.deb ...
Unpacking zlib1g-dev:amd64 (1:1.3.dfsg-3.1ubuntu2.3) ...
Selecting previously unselected package libpython3.12-dev:amd64.
Preparing to unpack .../36-libpython3.12-dev_3.12.3-1ubuntu0.19_amd64.deb ...
Unpacking libpython3.12-dev:amd64 (3.12.3-1ubuntu0.19) ...
Selecting previously unselected package libpython3-dev:amd64.
Preparing to unpack .../37-libpython3-dev_3.12.3-0ubuntu2.1_amd64.deb ...
Unpacking libpython3-dev:amd64 (3.12.3-0ubuntu2.1) ...
Selecting previously unselected package libssl-dev:amd64.
Preparing to unpack .../38-libssl-dev_3.0.13-0ubuntu3.18_amd64.deb ...
Unpacking libssl-dev:amd64 (3.0.13-0ubuntu3.18) ...
Selecting previously unselected package python3.12-dev.
Preparing to unpack .../39-python3.12-dev_3.12.3-1ubuntu0.19_amd64.deb ...
Unpacking python3.12-dev (3.12.3-1ubuntu0.19) ...
Selecting previously unselected package python3-dev.
Preparing to unpack .../40-python3-dev_3.12.3-0ubuntu2.1_amd64.deb ...
Unpacking python3-dev (3.12.3-0ubuntu2.1) ...
Selecting previously unselected package python3-pip-whl.
Preparing to unpack .../41-python3-pip-whl_24.0+dfsg-1ubuntu1.3_all.deb ...
Unpacking python3-pip-whl (24.0+dfsg-1ubuntu1.3) ...
Selecting previously unselected package python3-setuptools-whl.
Preparing to unpack .../42-python3-setuptools-whl_68.1.2-2ubuntu1.3_all.deb ...
Unpacking python3-setuptools-whl (68.1.2-2ubuntu1.3) ...
Selecting previously unselected package python3.12-venv.
Preparing to unpack .../43-python3.12-venv_3.12.3-1ubuntu0.19_amd64.deb ...
Unpacking python3.12-venv (3.12.3-1ubuntu0.19) ...
Selecting previously unselected package python3-venv.
Preparing to unpack .../44-python3-venv_3.12.3-0ubuntu2.1_amd64.deb ...
Unpacking python3-venv (3.12.3-0ubuntu2.1) ...
Selecting previously unselected package libffi-dev:amd64.
Preparing to unpack .../45-libffi-dev_3.4.6-1build1_amd64.deb ...
Unpacking libffi-dev:amd64 (3.4.6-1build1) ...
Setting up javascript-common (11+nmu1) ...
Setting up python3-setuptools-whl (68.1.2-2ubuntu1.3) ...
Setting up python3-pip-whl (24.0+dfsg-1ubuntu1.3) ...
Setting up binutils-common:amd64 (2.42-4ubuntu2.12) ...
Setting up libctf-nobfd0:amd64 (2.42-4ubuntu2.12) ...
Setting up libgomp1:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up libffi-dev:amd64 (3.4.6-1build1) ...
Setting up libsframe1:amd64 (2.42-4ubuntu2.12) ...
Setting up gcc-13-base:amd64 (13.3.0-6ubuntu2~24.04.2) ...
Setting up libexpat1-dev:amd64 (2.6.1-2ubuntu0.9) ...
Setting up libquadmath0:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up libssl-dev:amd64 (3.0.13-0ubuntu3.18) ...
Setting up libmpc3:amd64 (1.3.1-1build1.1) ...
Setting up libatomic1:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up libubsan1:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up zlib1g-dev:amd64 (1:1.3.dfsg-3.1ubuntu2.3) ...
Setting up libhwasan0:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up libasan8:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up libtsan2:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up libjs-jquery (3.6.1+dfsg+~3.5.14-1) ...
Setting up libbinutils:amd64 (2.42-4ubuntu2.12) ...
Setting up libisl23:amd64 (0.26-3build1.1) ...
Setting up libcc1-0:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up liblsan0:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up libitm1:amd64 (14.2.0-4ubuntu2~24.04.2) ...
Setting up libjs-underscore (1.13.4~dfsg+~1.11.4-3) ...
Setting up libctf0:amd64 (2.42-4ubuntu2.12) ...
Setting up python3.12-venv (3.12.3-1ubuntu0.19) ...
Setting up cpp-13-x86-64-linux-gnu (13.3.0-6ubuntu2~24.04.2) ...
Setting up libpython3.12-dev:amd64 (3.12.3-1ubuntu0.19) ...
Setting up libgprofng0:amd64 (2.42-4ubuntu2.12) ...
Setting up python3-venv (3.12.3-0ubuntu2.1) ...
Setting up python3.12-dev (3.12.3-1ubuntu0.19) ...
Setting up libjs-sphinxdoc (7.2.6-6) ...
Setting up libgcc-13-dev:amd64 (13.3.0-6ubuntu2~24.04.2) ...
Setting up binutils-x86-64-linux-gnu (2.42-4ubuntu2.12) ...
Setting up cpp-x86-64-linux-gnu (4:13.2.0-7ubuntu1) ...
Setting up libpython3-dev:amd64 (3.12.3-0ubuntu2.1) ...
Setting up cpp-13 (13.3.0-6ubuntu2~24.04.2) ...
Setting up gcc-13-x86-64-linux-gnu (13.3.0-6ubuntu2~24.04.2) ...
Setting up binutils (2.42-4ubuntu2.12) ...
Setting up python3-dev (3.12.3-0ubuntu2.1) ...
Setting up gcc-13 (13.3.0-6ubuntu2~24.04.2) ...
Setting up cpp (4:13.2.0-7ubuntu1) ...
Setting up gcc-x86-64-linux-gnu (4:13.2.0-7ubuntu1) ...
Setting up gcc (4:13.2.0-7ubuntu1) ...
Processing triggers for libc-bin (2.39-0ubuntu8.13) ...
Processing triggers for man-db (2.12.0-4build2) ...
Processing triggers for install-info (7.1-3build2) ...
Scanning processes...
Scanning linux images...

Running kernel seems to be up-to-date.

No services need to be restarted.

No containers need to be restarted.

No user sessions are running outdated binaries.

No VM guests are running outdated hypervisor (qemu) binaries on this host.
administrador@lab-aio:~$ python3 -m venv ~/venv-kolla
administrador@lab-aio:~$ source ~/venv-kolla/bin/activate
(venv-kolla) administrador@lab-aio:~$ pip install -U pip
Requirement already satisfied: pip in ./venv-kolla/lib/python3.12/site-packages (24.0)
Collecting pip
  Downloading pip-26.3.1-py3-none-any.whl.metadata (4.6 kB)
Downloading pip-26.3.1-py3-none-any.whl (2.0 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 2.0/2.0 MB 16.7 MB/s eta 0:00:00
Installing collected packages: pip
  Attempting uninstall: pip
    Found existing installation: pip 24.0
    Uninstalling pip-24.0:
      Successfully uninstalled pip-24.0
Successfully installed pip-26.3.1
(venv-kolla) administrador@lab-aio:~$ pip install 'ansible-core>=2.16,<2.16.99'
Collecting ansible-core<2.16.99,>=2.16
  Downloading ansible_core-2.16.20-py3-none-any.whl.metadata (6.9 kB)
Collecting jinja2>=3.0.0 (from ansible-core<2.16.99,>=2.16)
  Downloading jinja2-3.1.6-py3-none-any.whl.metadata (2.9 kB)
Collecting PyYAML>=5.1 (from ansible-core<2.16.99,>=2.16)
  Downloading pyyaml-6.0.5-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl.metadata (2.3 kB)
Collecting cryptography (from ansible-core<2.16.99,>=2.16)
  Downloading cryptography-51.0.1-cp311-abi3-manylinux_2_34_x86_64.whl.metadata (4.5 kB)
Collecting packaging (from ansible-core<2.16.99,>=2.16)
  Downloading packaging-26.4-py3-none-any.whl.metadata (3.5 kB)
Collecting resolvelib<1.1.0,>=0.5.3 (from ansible-core<2.16.99,>=2.16)
  Downloading resolvelib-1.0.1-py2.py3-none-any.whl.metadata (4.0 kB)
Collecting MarkupSafe>=2.0 (from jinja2>=3.0.0->ansible-core<2.16.99,>=2.16)
  Downloading markupsafe-3.0.4-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl.metadata (2.7 kB)
Collecting cffi>=2.0.0 (from cryptography->ansible-core<2.16.99,>=2.16)
  Downloading cffi-2.1.1-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.whl.metadata (2.5 kB)
Collecting pycparser (from cffi>=2.0.0->cryptography->ansible-core<2.16.99,>=2.16)
  Downloading pycparser-3.12-py3-none-any.whl.metadata (9.7 kB)
Downloading ansible_core-2.16.20-py3-none-any.whl (2.3 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 2.3/2.3 MB 23.5 MB/s  0:00:00
Downloading resolvelib-1.0.1-py2.py3-none-any.whl (17 kB)
Downloading jinja2-3.1.6-py3-none-any.whl (134 kB)
Downloading markupsafe-3.0.4-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl (22 kB)
Downloading pyyaml-6.0.5-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl (848 kB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 848.8/848.8 kB 37.8 MB/s  0:00:00
Downloading cryptography-51.0.1-cp311-abi3-manylinux_2_34_x86_64.whl (4.9 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 4.9/4.9 MB 69.9 MB/s  0:00:00
Downloading cffi-2.1.1-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.whl (221 kB)
Downloading packaging-26.4-py3-none-any.whl (140 kB)
Downloading pycparser-3.12-py3-none-any.whl (62 kB)
Installing collected packages: resolvelib, PyYAML, pycparser, packaging, MarkupSafe, jinja2, cffi, cryptography, ansible-core
Successfully installed MarkupSafe-3.0.4 PyYAML-6.0.5 ansible-core-2.16.20 cffi-2.1.1 cryptography-51.0.1 jinja2-3.1.6 packaging-26.4 pycparser-3.12 resolvelib-1.0.1
(venv-kolla) administrador@lab-aio:~$ pip install git+https://opendev.org/openstack/kolla-ansible@unmaintained/2024.1
Collecting git+https://opendev.org/openstack/kolla-ansible@unmaintained/2024.1
  Cloning https://opendev.org/openstack/kolla-ansible (to revision unmaintained/2024.1) to /tmp/pip-req-build-ar734mq2
  Running command git clone --filter=blob:none --quiet https://opendev.org/openstack/kolla-ansible /tmp/pip-req-build-ar734mq2
  Running command git checkout -b unmaintained/2024.1 --track origin/unmaintained/2024.1
  Switched to a new branch 'unmaintained/2024.1'
  branch 'unmaintained/2024.1' set up to track 'origin/unmaintained/2024.1'.
  Resolved https://opendev.org/openstack/kolla-ansible to commit a8be33be844c0b77374a1d4b4d6020553e6672df
  Installing build dependencies ... done
  Getting requirements to build wheel ... done
  Installing backend dependencies ... done
  Preparing metadata (pyproject.toml) ... done
Collecting pbr!=2.1.0,>=2.0.0 (from kolla-ansible==18.8.1.dev21)
  Using cached pbr-7.1.3-py2.py3-none-any.whl.metadata (4.1 kB)
Collecting oslo.config>=5.2.0 (from kolla-ansible==18.8.1.dev21)
  Downloading oslo_config-10.8.1-py3-none-any.whl.metadata (2.5 kB)
Requirement already satisfied: PyYAML>=3.12 in ./venv-kolla/lib/python3.12/site-packages (from kolla-ansible==18.8.1.dev21) (6.0.5)
Requirement already satisfied: cryptography>=2.1 in ./venv-kolla/lib/python3.12/site-packages (from kolla-ansible==18.8.1.dev21) (51.0.1)
Collecting oslo.utils>=3.33.0 (from kolla-ansible==18.8.1.dev21)
  Downloading oslo_utils-10.4.0-py3-none-any.whl.metadata (2.2 kB)
Requirement already satisfied: Jinja2>=3 in ./venv-kolla/lib/python3.12/site-packages (from kolla-ansible==18.8.1.dev21) (3.1.6)
Collecting jmespath>=0.9.3 (from kolla-ansible==18.8.1.dev21)
  Downloading jmespath-1.1.0-py3-none-any.whl.metadata (7.6 kB)
Collecting hvac>=0.10.1 (from kolla-ansible==18.8.1.dev21)
  Downloading hvac-2.4.0-py3-none-any.whl.metadata (3.3 kB)
Collecting bcrypt>=3.0.0 (from kolla-ansible==18.8.1.dev21)
  Downloading bcrypt-5.1.0-cp39-abi3-manylinux_2_34_x86_64.whl.metadata (6.2 kB)
Collecting passlib>=1.0.0 (from passlib[bcrypt]>=1.0.0->kolla-ansible==18.8.1.dev21)
  Downloading passlib-1.9.6-py3-none-any.whl.metadata (3.8 kB)
Requirement already satisfied: cffi>=2.0.0 in ./venv-kolla/lib/python3.12/site-packages (from cryptography>=2.1->kolla-ansible==18.8.1.dev21) (2.1.1)
Requirement already satisfied: pycparser in ./venv-kolla/lib/python3.12/site-packages (from cffi>=2.0.0->cryptography>=2.1->kolla-ansible==18.8.1.dev21) (3.12)
Collecting requests<3.0.0,>=2.27.1 (from hvac>=0.10.1->kolla-ansible==18.8.1.dev21)
  Downloading requests-2.34.2-py3-none-any.whl.metadata (4.8 kB)
Collecting charset_normalizer<4,>=2 (from requests<3.0.0,>=2.27.1->hvac>=0.10.1->kolla-ansible==18.8.1.dev21)
  Downloading charset_normalizer-3.5.3-cp312-cp312-manylinux1_x86_64.manylinux_2_28_x86_64.manylinux_2_5_x86_64.whl.metadata (43 kB)
Collecting idna<4,>=2.5 (from requests<3.0.0,>=2.27.1->hvac>=0.10.1->kolla-ansible==18.8.1.dev21)
  Downloading idna-3.22-py3-none-any.whl.metadata (7.2 kB)
Collecting urllib3<3,>=1.26 (from requests<3.0.0,>=2.27.1->hvac>=0.10.1->kolla-ansible==18.8.1.dev21)
  Downloading urllib3-2.8.1-py3-none-any.whl.metadata (6.9 kB)
Collecting certifi>=2023.5.7 (from requests<3.0.0,>=2.27.1->hvac>=0.10.1->kolla-ansible==18.8.1.dev21)
  Downloading certifi-2026.11.20-py3-none-any.whl.metadata (2.5 kB)
Requirement already satisfied: MarkupSafe>=2.0 in ./venv-kolla/lib/python3.12/site-packages (from Jinja2>=3->kolla-ansible==18.8.1.dev21) (3.0.4)
Collecting netaddr>=0.7.18 (from oslo.config>=5.2.0->kolla-ansible==18.8.1.dev21)
  Downloading netaddr-1.3.0-py3-none-any.whl.metadata (5.0 kB)
Collecting stevedore>=5.6.0 (from oslo.config>=5.2.0->kolla-ansible==18.8.1.dev21)
  Downloading stevedore-5.10.0-py3-none-any.whl.metadata (2.3 kB)
Collecting oslo.i18n>=3.15.3 (from oslo.config>=5.2.0->kolla-ansible==18.8.1.dev21)
  Downloading oslo_i18n-6.9.0-py3-none-any.whl.metadata (2.0 kB)
Collecting rfc3986>=1.2.0 (from oslo.config>=5.2.0->kolla-ansible==18.8.1.dev21)
  Downloading rfc3986-2.0.0-py2.py3-none-any.whl.metadata (6.6 kB)
Collecting typing-extensions>=4.11.0 (from oslo.config>=5.2.0->kolla-ansible==18.8.1.dev21)
  Downloading typing_extensions-4.16.0-py3-none-any.whl.metadata (3.3 kB)
Collecting iso8601>=0.1.11 (from oslo.utils>=3.33.0->kolla-ansible==18.8.1.dev21)
  Downloading iso8601-2.1.0-py3-none-any.whl.metadata (3.7 kB)
Collecting pyparsing>=3.0.0 (from oslo.utils>=3.33.0->kolla-ansible==18.8.1.dev21)
  Downloading pyparsing-3.3.4-py3-none-any.whl.metadata (5.8 kB)
Requirement already satisfied: packaging>=20.4 in ./venv-kolla/lib/python3.12/site-packages (from oslo.utils>=3.33.0->kolla-ansible==18.8.1.dev21) (26.4)
Collecting psutil>=3.2.2 (from oslo.utils>=3.33.0->kolla-ansible==18.8.1.dev21)
  Downloading psutil-7.2.2-cp36-abi3-manylinux2010_x86_64.manylinux_2_12_x86_64.manylinux_2_28_x86_64.whl.metadata (22 kB)
Collecting setuptools (from pbr!=2.1.0,>=2.0.0->kolla-ansible==18.8.1.dev21)
  Using cached setuptools-84.2.1-py3-none-any.whl.metadata (6.6 kB)
Downloading bcrypt-5.1.0-cp39-abi3-manylinux_2_34_x86_64.whl (265 kB)
Downloading hvac-2.4.0-py3-none-any.whl (155 kB)
Downloading requests-2.34.2-py3-none-any.whl (73 kB)
Downloading charset_normalizer-3.5.3-cp312-cp312-manylinux1_x86_64.manylinux_2_28_x86_64.manylinux_2_5_x86_64.whl (257 kB)
Downloading idna-3.22-py3-none-any.whl (70 kB)
Downloading urllib3-2.8.1-py3-none-any.whl (137 kB)
Downloading certifi-2026.11.20-py3-none-any.whl (127 kB)
Downloading jmespath-1.1.0-py3-none-any.whl (20 kB)
Downloading oslo_config-10.8.1-py3-none-any.whl (145 kB)
Downloading netaddr-1.3.0-py3-none-any.whl (2.3 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 2.3/2.3 MB 13.7 MB/s  0:00:00
Downloading oslo_i18n-6.9.0-py3-none-any.whl (47 kB)
Downloading oslo_utils-10.4.0-py3-none-any.whl (156 kB)
Downloading iso8601-2.1.0-py3-none-any.whl (7.5 kB)
Downloading passlib-1.9.6-py3-none-any.whl (307 kB)
Using cached pbr-7.1.3-py2.py3-none-any.whl (136 kB)
Downloading psutil-7.2.2-cp36-abi3-manylinux2010_x86_64.manylinux_2_12_x86_64.manylinux_2_28_x86_64.whl (155 kB)
Downloading pyparsing-3.3.4-py3-none-any.whl (124 kB)
Downloading rfc3986-2.0.0-py2.py3-none-any.whl (31 kB)
Downloading stevedore-5.10.0-py3-none-any.whl (56 kB)
Downloading typing_extensions-4.16.0-py3-none-any.whl (45 kB)
Using cached setuptools-84.2.1-py3-none-any.whl (876 kB)
Building wheels for collected packages: kolla-ansible
  Building wheel for kolla-ansible (pyproject.toml) ... done
  Created wheel for kolla-ansible: filename=kolla_ansible-18.8.1.dev21-py3-none-any.whl size=1375076 sha256=1906a751cadf2670f322eb07b76bccda4aa3f9145355244aa9c553f47d33b2d2
  Stored in directory: /tmp/pip-ephem-wheel-cache-de6sm6d8/wheels/10/f0/af/4fd910334df04dc203bec61a75d32d1a78726d99be2ae054f6
Successfully built kolla-ansible
Installing collected packages: urllib3, typing-extensions, stevedore, setuptools, rfc3986, pyparsing, psutil, passlib, netaddr, jmespath, iso8601, idna, charset_normalizer, certifi, bcrypt, requests, pbr, oslo.i18n, hvac, oslo.utils, oslo.config, kolla-ansible
Successfully installed bcrypt-5.1.0 certifi-2026.11.20 charset_normalizer-3.5.3 hvac-2.4.0 idna-3.22 iso8601-2.1.0 jmespath-1.1.0 kolla-ansible-18.8.1.dev21 netaddr-1.3.0 oslo.config-10.8.1 oslo.i18n-6.9.0 oslo.utils-10.4.0 passlib-1.9.6 pbr-7.1.3 psutil-7.2.2 pyparsing-3.3.4 requests-2.34.2 rfc3986-2.0.0 setuptools-84.2.1 stevedore-5.10.0 typing-extensions-4.16.0 urllib3-2.8.1
(venv-kolla) administrador@lab-aio:~$ pip install python-openstackclient -c

Usage:
  pip install [options] <requirement specifier> [package-index-options] ...
  pip install [options] -r <requirements file> [package-index-options] ...
  pip install [options] [-e] <vcs project url> ...
  pip install [options] [-e] <local project path> ...
  pip install [options] <archive url/path> ...

-c option requires 1 argument
(venv-kolla) administrador@lab-aio:~$ pip install python-openstackclient -c https://releases.openstack.org/constraints/upper/2024.1
Collecting python-openstackclient
  Downloading python_openstackclient-6.6.1-py3-none-any.whl.metadata (6.6 kB)
Collecting cliff>=3.5.0 (from python-openstackclient)
  Downloading cliff-4.6.0-py3-none-any.whl.metadata (2.1 kB)
Collecting cryptography>=2.7 (from python-openstackclient)
  Downloading cryptography-42.0.4-cp39-abi3-manylinux_2_28_x86_64.whl.metadata (5.3 kB)
Requirement already satisfied: iso8601>=0.1.11 in ./venv-kolla/lib/python3.12/site-packages (from python-openstackclient) (2.1.0)
Collecting openstacksdk>=2.0.0 (from python-openstackclient)
  Downloading openstacksdk-3.0.0-py3-none-any.whl.metadata (9.4 kB)
Collecting osc-lib>=2.3.0 (from python-openstackclient)
  Downloading osc_lib-3.0.1-py3-none-any.whl.metadata (3.6 kB)
Collecting oslo.i18n>=3.15.3 (from python-openstackclient)
  Downloading oslo.i18n-6.3.0-py3-none-any.whl.metadata (2.1 kB)
Collecting pbr!=2.1.0,>=2.0.0 (from python-openstackclient)
  Downloading pbr-6.0.0-py2.py3-none-any.whl.metadata (1.3 kB)
Collecting python-cinderclient>=3.3.0 (from python-openstackclient)
  Downloading python_cinderclient-9.5.0-py3-none-any.whl.metadata (19 kB)
Collecting python-keystoneclient>=3.22.0 (from python-openstackclient)
  Downloading python_keystoneclient-5.4.0-py3-none-any.whl.metadata (3.7 kB)
Collecting python-novaclient>=18.1.0 (from python-openstackclient)
  Downloading python_novaclient-18.6.0-py3-none-any.whl.metadata (3.0 kB)
Collecting requests>=2.14.2 (from python-openstackclient)
  Downloading requests-2.31.0-py3-none-any.whl.metadata (4.6 kB)
Collecting stevedore>=2.0.1 (from python-openstackclient)
  Downloading stevedore-5.2.0-py3-none-any.whl.metadata (2.3 kB)
Collecting PrettyTable>=0.7.2 (from cliff>=3.5.0->python-openstackclient)
  Downloading prettytable-3.9.0-py3-none-any.whl.metadata (26 kB)
Collecting PyYAML>=3.12 (from cliff>=3.5.0->python-openstackclient)
  Downloading PyYAML-6.0.1-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl.metadata (2.1 kB)
Collecting autopage>=0.4.0 (from cliff>=3.5.0->python-openstackclient)
  Downloading autopage-0.5.2-py3-none-any.whl.metadata (7.9 kB)
Collecting cmd2>=1.0.0 (from cliff>=3.5.0->python-openstackclient)
  Downloading cmd2-2.4.3-py3-none-any.whl.metadata (12 kB)
Collecting attrs>=16.3.0 (from cmd2>=1.0.0->cliff>=3.5.0->python-openstackclient)
  Downloading attrs-23.2.0-py3-none-any.whl.metadata (9.5 kB)
Collecting pyperclip>=1.6 (from cmd2>=1.0.0->cliff>=3.5.0->python-openstackclient)
  Downloading pyperclip-1.8.2.tar.gz (20 kB)
  Installing build dependencies ... done
  Getting requirements to build wheel ... done
  Preparing metadata (pyproject.toml) ... done
Collecting wcwidth>=0.1.7 (from cmd2>=1.0.0->cliff>=3.5.0->python-openstackclient)
  Downloading wcwidth-0.2.13-py2.py3-none-any.whl.metadata (14 kB)
Collecting cffi>=1.12 (from cryptography>=2.7->python-openstackclient)
  Downloading cffi-1.16.0-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl.metadata (1.5 kB)
Collecting pycparser (from cffi>=1.12->cryptography>=2.7->python-openstackclient)
  Downloading pycparser-2.21-py2.py3-none-any.whl.metadata (1.1 kB)
Collecting decorator>=4.4.1 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading decorator-5.1.1-py3-none-any.whl.metadata (4.0 kB)
Collecting dogpile.cache>=0.6.5 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading dogpile.cache-1.3.1-py3-none-any.whl.metadata (5.2 kB)
Collecting jmespath>=0.9.0 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading jmespath-1.0.1-py3-none-any.whl.metadata (7.6 kB)
Collecting jsonpatch!=1.20,>=1.16 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading jsonpatch-1.33-py2.py3-none-any.whl.metadata (3.0 kB)
Collecting keystoneauth1>=3.18.0 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading keystoneauth1-5.6.1-py3-none-any.whl.metadata (4.1 kB)
Collecting netifaces>=0.10.4 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading netifaces-0.11.0.tar.gz (30 kB)
  Installing build dependencies ... done
  Getting requirements to build wheel ... done
  Preparing metadata (pyproject.toml) ... done
Collecting os-service-types>=1.7.0 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading os_service_types-1.7.0-py2.py3-none-any.whl.metadata (1.7 kB)
Collecting platformdirs>=3 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading platformdirs-4.2.0-py3-none-any.whl.metadata (11 kB)
Collecting requestsexceptions>=1.2.0 (from openstacksdk>=2.0.0->python-openstackclient)
  Downloading requestsexceptions-1.4.0-py2.py3-none-any.whl.metadata (1.2 kB)
Collecting jsonpointer>=1.9 (from jsonpatch!=1.20,>=1.16->openstacksdk>=2.0.0->python-openstackclient)
  Downloading jsonpointer-2.4-py2.py3-none-any.whl.metadata (2.5 kB)
Collecting oslo.utils>=3.33.0 (from osc-lib>=2.3.0->python-openstackclient)
  Downloading oslo.utils-7.1.0-py3-none-any.whl.metadata (2.3 kB)
Collecting simplejson>=3.5.1 (from osc-lib>=2.3.0->python-openstackclient)
  Downloading simplejson-3.19.2-cp312-cp312-manylinux_2_5_x86_64.manylinux1_x86_64.manylinux_2_17_x86_64.manylinux2014_x86_64.whl.metadata (3.1 kB)
Collecting debtcollector>=1.2.0 (from oslo.utils>=3.33.0->osc-lib>=2.3.0->python-openstackclient)
  Downloading debtcollector-3.0.0-py3-none-any.whl.metadata (2.3 kB)
Collecting netaddr>=0.7.18 (from oslo.utils>=3.33.0->osc-lib>=2.3.0->python-openstackclient)
  Downloading netaddr-0.10.1-py2.py3-none-any.whl.metadata (4.8 kB)
Collecting packaging>=20.4 (from oslo.utils>=3.33.0->osc-lib>=2.3.0->python-openstackclient)
  Downloading packaging-23.2-py3-none-any.whl.metadata (3.2 kB)
Collecting pyparsing>=2.1.0 (from oslo.utils>=3.33.0->osc-lib>=2.3.0->python-openstackclient)
  Downloading pyparsing-3.1.1-py3-none-any.whl.metadata (5.1 kB)
Collecting tzdata>=2022.4 (from oslo.utils>=3.33.0->osc-lib>=2.3.0->python-openstackclient)
  Downloading tzdata-2024.1-py2.py3-none-any.whl.metadata (1.4 kB)
Collecting wrapt>=1.7.0 (from debtcollector>=1.2.0->oslo.utils>=3.33.0->osc-lib>=2.3.0->python-openstackclient)
  Downloading wrapt-1.16.0-cp312-cp312-manylinux_2_5_x86_64.manylinux1_x86_64.manylinux_2_17_x86_64.manylinux2014_x86_64.whl.metadata (6.6 kB)
Collecting oslo.config>=5.2.0 (from python-keystoneclient>=3.22.0->python-openstackclient)
  Downloading oslo.config-9.4.0-py3-none-any.whl.metadata (3.0 kB)
Collecting oslo.serialization!=2.19.1,>=2.18.0 (from python-keystoneclient>=3.22.0->python-openstackclient)
  Downloading oslo.serialization-5.4.1-py3-none-any.whl.metadata (2.3 kB)
Requirement already satisfied: rfc3986>=1.2.0 in ./venv-kolla/lib/python3.12/site-packages (from oslo.config>=5.2.0->python-keystoneclient>=3.22.0->python-openstackclient) (2.0.0)
Collecting msgpack>=0.5.2 (from oslo.serialization!=2.19.1,>=2.18.0->python-keystoneclient>=3.22.0->python-openstackclient)
  Downloading msgpack-1.0.7-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl.metadata (9.1 kB)
Collecting charset-normalizer<4,>=2 (from requests>=2.14.2->python-openstackclient)
  Downloading charset_normalizer-3.3.2-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl.metadata (33 kB)
Collecting idna<4,>=2.5 (from requests>=2.14.2->python-openstackclient)
  Downloading idna-3.6-py3-none-any.whl.metadata (9.9 kB)
Collecting urllib3<3,>=1.21.1 (from requests>=2.14.2->python-openstackclient)
  Downloading urllib3-1.26.18-py2.py3-none-any.whl.metadata (48 kB)
Requirement already satisfied: certifi>=2017.4.17 in ./venv-kolla/lib/python3.12/site-packages (from requests>=2.14.2->python-openstackclient) (2026.11.20)
Downloading python_openstackclient-6.6.1-py3-none-any.whl (1.1 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 1.1/1.1 MB 8.5 MB/s  0:00:00
Downloading cliff-4.6.0-py3-none-any.whl (81 kB)
Downloading autopage-0.5.2-py3-none-any.whl (30 kB)
Downloading cmd2-2.4.3-py3-none-any.whl (147 kB)
Downloading attrs-23.2.0-py3-none-any.whl (60 kB)
Downloading cryptography-42.0.4-cp39-abi3-manylinux_2_28_x86_64.whl (4.6 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 4.6/4.6 MB 60.0 MB/s  0:00:00
Downloading cffi-1.16.0-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl (477 kB)
Downloading openstacksdk-3.0.0-py3-none-any.whl (1.7 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 1.7/1.7 MB 17.9 MB/s  0:00:00
Downloading decorator-5.1.1-py3-none-any.whl (9.1 kB)
Downloading dogpile.cache-1.3.1-py3-none-any.whl (57 kB)
Downloading jmespath-1.0.1-py3-none-any.whl (20 kB)
Downloading jsonpatch-1.33-py2.py3-none-any.whl (12 kB)
Downloading jsonpointer-2.4-py2.py3-none-any.whl (7.8 kB)
Downloading keystoneauth1-5.6.1-py3-none-any.whl (323 kB)
Downloading os_service_types-1.7.0-py2.py3-none-any.whl (24 kB)
Downloading osc_lib-3.0.1-py3-none-any.whl (89 kB)
Downloading oslo.i18n-6.3.0-py3-none-any.whl (46 kB)
Downloading oslo.utils-7.1.0-py3-none-any.whl (101 kB)
Downloading debtcollector-3.0.0-py3-none-any.whl (23 kB)
Downloading netaddr-0.10.1-py2.py3-none-any.whl (2.2 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 2.2/2.2 MB 39.8 MB/s  0:00:00
Downloading packaging-23.2-py3-none-any.whl (53 kB)
Downloading pbr-6.0.0-py2.py3-none-any.whl (107 kB)
Downloading platformdirs-4.2.0-py3-none-any.whl (17 kB)
Downloading prettytable-3.9.0-py3-none-any.whl (27 kB)
Downloading pyparsing-3.1.1-py3-none-any.whl (103 kB)
Downloading python_cinderclient-9.5.0-py3-none-any.whl (256 kB)
Downloading python_keystoneclient-5.4.0-py3-none-any.whl (397 kB)
Downloading oslo.config-9.4.0-py3-none-any.whl (128 kB)
Downloading oslo.serialization-5.4.1-py3-none-any.whl (26 kB)
Downloading msgpack-1.0.7-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl (559 kB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 559.0/559.0 kB 10.6 MB/s  0:00:00
Downloading python_novaclient-18.6.0-py3-none-any.whl (335 kB)
Downloading PyYAML-6.0.1-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl (724 kB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 725.0/725.0 kB 21.6 MB/s  0:00:00
Downloading requests-2.31.0-py3-none-any.whl (62 kB)
Downloading charset_normalizer-3.3.2-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl (141 kB)
Downloading idna-3.6-py3-none-any.whl (61 kB)
Downloading urllib3-1.26.18-py2.py3-none-any.whl (143 kB)
Downloading requestsexceptions-1.4.0-py2.py3-none-any.whl (3.8 kB)
Downloading simplejson-3.19.2-cp312-cp312-manylinux_2_5_x86_64.manylinux1_x86_64.manylinux_2_17_x86_64.manylinux2014_x86_64.whl (152 kB)
Downloading stevedore-5.2.0-py3-none-any.whl (49 kB)
Downloading tzdata-2024.1-py2.py3-none-any.whl (345 kB)
Downloading wcwidth-0.2.13-py2.py3-none-any.whl (34 kB)
Downloading wrapt-1.16.0-cp312-cp312-manylinux_2_5_x86_64.manylinux1_x86_64.manylinux_2_17_x86_64.manylinux2014_x86_64.whl (87 kB)
Downloading pycparser-2.21-py2.py3-none-any.whl (118 kB)
Building wheels for collected packages: netifaces, pyperclip
  Building wheel for netifaces (pyproject.toml) ... done
  Created wheel for netifaces: filename=netifaces-0.11.0-cp312-cp312-linux_x86_64.whl size=35955 sha256=34be83287a19fee305a61eb653fa8ced3dc9c640e7a15bdf26b1fc6ed48b44e1
  Stored in directory: /home/administrador/.cache/pip/wheels/63/fa/57/da80d0ffc8f993315c479b7cd4c8fb1c23910c8baccf6b1b27
  Building wheel for pyperclip (pyproject.toml) ... done
  Created wheel for pyperclip: filename=pyperclip-1.8.2-py3-none-any.whl size=11220 sha256=0cd766e1ff6f1c98f3fc0970d42e3d9d81a441880620a6488f1548e6bba991a8
  Stored in directory: /home/administrador/.cache/pip/wheels/b7/e1/45/ce0a91b8cdfed625867580ed90242e4581c4995f69fd062e07
Successfully built netifaces pyperclip
Installing collected packages: wcwidth, requestsexceptions, pyperclip, netifaces, netaddr, wrapt, urllib3, tzdata, simplejson, PyYAML, pyparsing, pycparser, PrettyTable, platformdirs, pbr, packaging, msgpack, jsonpointer, jmespath, idna, decorator, charset-normalizer, autopage, attrs, stevedore, requests, oslo.i18n, os-service-types, jsonpatch, debtcollector, cmd2, cffi, oslo.utils, oslo.config, keystoneauth1, dogpile.cache, cryptography, cliff, python-cinderclient, oslo.serialization, openstacksdk, python-novaclient, python-keystoneclient, osc-lib, python-openstackclient
  Attempting uninstall: netaddr
    Found existing installation: netaddr 1.3.0
    Uninstalling netaddr-1.3.0:
      Successfully uninstalled netaddr-1.3.0
  Attempting uninstall: urllib3
    Found existing installation: urllib3 2.8.1
    Uninstalling urllib3-2.8.1:
      Successfully uninstalled urllib3-2.8.1
  Attempting uninstall: PyYAML
    Found existing installation: PyYAML 6.0.5
    Uninstalling PyYAML-6.0.5:
      Successfully uninstalled PyYAML-6.0.5
  Attempting uninstall: pyparsing
    Found existing installation: pyparsing 3.3.4
    Uninstalling pyparsing-3.3.4:
      Successfully uninstalled pyparsing-3.3.4
  Attempting uninstall: pycparser
    Found existing installation: pycparser 3.12
    Uninstalling pycparser-3.12:
      Successfully uninstalled pycparser-3.12
  Attempting uninstall: pbr
    Found existing installation: pbr 7.1.3
    Uninstalling pbr-7.1.3:
      Successfully uninstalled pbr-7.1.3
  Attempting uninstall: packaging
    Found existing installation: packaging 26.4
    Uninstalling packaging-26.4:
      Successfully uninstalled packaging-26.4
  Attempting uninstall: jmespath
    Found existing installation: jmespath 1.1.0
    Uninstalling jmespath-1.1.0:
      Successfully uninstalled jmespath-1.1.0
  Attempting uninstall: idna
    Found existing installation: idna 3.22
    Uninstalling idna-3.22:
      Successfully uninstalled idna-3.22
  Attempting uninstall: charset-normalizer
    Found existing installation: charset-normalizer 3.5.3
    Uninstalling charset-normalizer-3.5.3:
      Successfully uninstalled charset-normalizer-3.5.3
  Attempting uninstall: stevedore
    Found existing installation: stevedore 5.10.0
    Uninstalling stevedore-5.10.0:
      Successfully uninstalled stevedore-5.10.0
  Attempting uninstall: requests
    Found existing installation: requests 2.34.2
    Uninstalling requests-2.34.2:
      Successfully uninstalled requests-2.34.2
  Attempting uninstall: oslo.i18n
    Found existing installation: oslo.i18n 6.9.0
    Uninstalling oslo.i18n-6.9.0:
      Successfully uninstalled oslo.i18n-6.9.0
  Attempting uninstall: cffi
    Found existing installation: cffi 2.1.1
    Uninstalling cffi-2.1.1:
      Successfully uninstalled cffi-2.1.1
  Attempting uninstall: oslo.utils
    Found existing installation: oslo.utils 10.4.0
    Uninstalling oslo.utils-10.4.0:
      Successfully uninstalled oslo.utils-10.4.0
  Attempting uninstall: oslo.config
    Found existing installation: oslo.config 10.8.1
    Uninstalling oslo.config-10.8.1:
      Successfully uninstalled oslo.config-10.8.1
  Attempting uninstall: cryptography
    Found existing installation: cryptography 51.0.1
    Uninstalling cryptography-51.0.1:
      Successfully uninstalled cryptography-51.0.1
Successfully installed PrettyTable-3.9.0 PyYAML-6.0.1 attrs-23.2.0 autopage-0.5.2 cffi-1.16.0 charset-normalizer-3.3.2 cliff-4.6.0 cmd2-2.4.3 cryptography-42.0.4 debtcollector-3.0.0 decorator-5.1.1 dogpile.cache-1.3.1 idna-3.6 jmespath-1.0.1 jsonpatch-1.33 jsonpointer-2.4 keystoneauth1-5.6.1 msgpack-1.0.7 netaddr-0.10.1 netifaces-0.11.0 openstacksdk-3.0.0 os-service-types-1.7.0 osc-lib-3.0.1 oslo.config-9.4.0 oslo.i18n-6.3.0 oslo.serialization-5.4.1 oslo.utils-7.1.0 packaging-23.2 pbr-6.0.0 platformdirs-4.2.0 pycparser-2.21 pyparsing-3.1.1 pyperclip-1.8.2 python-cinderclient-9.5.0 python-keystoneclient-5.4.0 python-novaclient-18.6.0 python-openstackclient-6.6.1 requests-2.31.0 requestsexceptions-1.4.0 simplejson-3.19.2 stevedore-5.2.0 tzdata-2024.1 urllib3-1.26.18 wcwidth-0.2.13 wrapt-1.16.0
(venv-kolla) administrador@lab-aio:~$ kolla-ansible install-deps
Installing Ansible Galaxy dependencies
Starting galaxy collection install process
Process install dependency map
Cloning into '/home/administrador/.ansible/tmp/ansible-local-280544wvnmy8/tmpsagwngm_/ansible-collection-kollada1bfi08'...
remote: Enumerating objects: 2160, done.
remote: Counting objects: 100% (912/912), done.
remote: Compressing objects: 100% (514/514), done.
remote: Total 2160 (delta 807), reused 398 (delta 398), pack-reused 1248 (from 1)
Receiving objects: 100% (2160/2160), 313.09 KiB | 1.44 MiB/s, done.
Resolving deltas: 100% (1154/1154), done.
branch 'unmaintained/2024.1' set up to track 'origin/unmaintained/2024.1'.
Switched to a new branch 'unmaintained/2024.1'
Starting collection install process
Installing 'openstack.kolla:1.0.0' to '/home/administrador/.ansible/collections/ansible_collections/openstack/kolla'
Created collection for openstack.kolla:1.0.0 at /home/administrador/.ansible/collections/ansible_collections/openstack/kolla
openstack.kolla:1.0.0 was installed successfully
Starting galaxy collection install process
Process install dependency map
Starting collection install process
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/ansible-posix-1.6.2.tar.gz to /home/administrador/.ansible/tmp/ansible-local-282378ri3_nl/tmpczrlryh9/ansible-posix-1.6.2-kq039u0s
Installing 'ansible.posix:1.6.2' to '/home/administrador/.ansible/collections/ansible_collections/ansible/posix'
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/ansible-utils-4.1.0.tar.gz to /home/administrador/.ansible/tmp/ansible-local-282378ri3_nl/tmpczrlryh9/ansible-utils-4.1.0-3apqktr8
ansible.posix:1.6.2 was installed successfully
Installing 'ansible.utils:4.1.0' to '/home/administrador/.ansible/collections/ansible_collections/ansible/utils'
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/ansible-netcommon-4.1.0.tar.gz to /home/administrador/.ansible/tmp/ansible-local-282378ri3_nl/tmpczrlryh9/ansible-netcommon-4.1.0-bp0w0qvs
ansible.utils:4.1.0 was installed successfully
Installing 'ansible.netcommon:4.1.0' to '/home/administrador/.ansible/collections/ansible_collections/ansible/netcommon'
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/containers-podman-1.21.2.tar.gz to /home/administrador/.ansible/tmp/ansible-local-282378ri3_nl/tmpczrlryh9/containers-podman-1.21.2-enpgb6zj
ansible.netcommon:4.1.0 was installed successfully
Installing 'containers.podman:1.21.2' to '/home/administrador/.ansible/collections/ansible_collections/containers/podman'
containers.podman:1.21.2 was installed successfully
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/community-crypto-2.26.9.tar.gz to /home/administrador/.ansible/tmp/ansible-local-282378ri3_nl/tmpczrlryh9/community-crypto-2.26.9-ah2_5at2
Installing 'community.crypto:2.26.9' to '/home/administrador/.ansible/collections/ansible_collections/community/crypto'
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/community-docker-3.13.10.tar.gz to /home/administrador/.ansible/tmp/ansible-local-282378ri3_nl/tmpczrlryh9/community-docker-3.13.10-ewo5auot
community.crypto:2.26.9 was installed successfully
Installing 'community.docker:3.13.10' to '/home/administrador/.ansible/collections/ansible_collections/community/docker'
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/community-library_inventory_filtering_v1-1.1.5.tar.gz to /home/administrador/.ansible/tmp/ansible-local-282378ri3_nl/tmpczrlryh9/community-library_inventory_filtering_v1-1.1.5-yuek8jza
community.docker:3.13.10 was installed successfully
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/community-general-6.6.9.tar.gz to /home/administrador/.ansible/tmp/ansible-local-282378ri3_nl/tmpczrlryh9/community-general-6.6.9-nq4__03n
Installing 'community.library_inventory_filtering_v1:1.1.5' to '/home/administrador/.ansible/collections/ansible_collections/community/library_inventory_filtering_v1'
community.library_inventory_filtering_v1:1.1.5 was installed successfully
Installing 'community.general:6.6.9' to '/home/administrador/.ansible/collections/ansible_collections/community/general'
community.general:6.6.9 was installed successfully
(venv-kolla) administrador@lab-aio:~$ sudo mkdir -p /etc/kolla
(venv-kolla) administrador@lab-aio:~$ sudo chown "$USER:$USER" /etc/kolla
(venv-kolla) administrador@lab-aio:~$ cp -r ~/venv-kolla/share/kolla-ansible/etc_examples/kolla/* /etc/kolla/
(venv-kolla) administrador@lab-aio:~$ cp ~/venv-kolla/share/kolla-ansible/ansible/inventory/all-in-one ~/all-in-one
(venv-kolla) administrador@lab-aio:~$ kolla-ansible --version
18.8.1
(venv-kolla) administrador@lab-aio:~$ ansible --version
ansible [core 2.16.20]
  config file = None
  configured module search path = ['/home/administrador/.ansible/plugins/modules', '/usr/share/ansible/plugins/modules']
  ansible python module location = /home/administrador/venv-kolla/lib/python3.12/site-packages/ansible
  ansible collection location = /home/administrador/.ansible/collections:/usr/share/ansible/collections
  executable location = /home/administrador/venv-kolla/bin/ansible
  python version = 3.12.3 (main, Dec 15 2026, 18:28:39) [GCC 13.3.0] (/home/administrador/venv-kolla/bin/python3)
  jinja version = 3.1.6
  libyaml = True
(venv-kolla) administrador@lab-aio:~$ openstack --version
openstack 6.6.1
```

## Interpretación y comprobación

- **Entorno virtual e instalación real:** todas las herramientas quedaron instaladas dentro de `~/venv-kolla` sobre Python `3.12.3` (Ubuntu 24.04 LTS), sin modificar el Python del sistema.
- **Versiones reales verificadas en `lab-aio`:**
  - `kolla-ansible`: **`18.8.1`** (rama `unmaintained/2024.1`, commit `a8be33be844c0b77374a1d4b4d6020553e6672df`).
  - `ansible-core`: **`2.16.20`** (dentro del rango oficial `>=2.16,<2.16.99`).
  - `python-openstackclient`: **`6.6.1`** (instalado tras un primer intento truncado `-c` sin URL, conservado en la salida; la URL `https://releases.openstack.org/constraints/upper/2024.1` funcionó correctamente).
  - Colecciones de Galaxy instaladas por `kolla-ansible install-deps`: `openstack.kolla:1.0.0`, `ansible.posix:1.6.2`, `ansible.utils:4.1.0`, `ansible.netcommon:4.1.0`, `containers.podman:1.21.2`, `community.crypto:2.26.9`, `community.docker:3.13.10`, `community.library_inventory_filtering_v1:1.1.5`, `community.general:6.6.9`.
- **Plantillas copiadas:** `/etc/kolla/*` (propiedad de `administrador:administrador`) y `~/all-in-one`.
