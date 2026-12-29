# Evidencia: M2-2 Pasos 5 a 7 · Discos Cinder/Swift, `globals.yml` y `passwords.yml` (`lab-aio`)

| Campo | Valor |
|---|---|
| **Fecha** | 2026-12-23 |
| **Nodo / Entorno** | `lab-aio` (Perfil A) · ejecutado sobre host de laboratorio (Intel) |
| **Módulo / Laboratorio** | [M2-2 · Pasos 5, 6 y 7](../../docs/02-laboratorio/m2-2-aio-hyperv.md#paso-5--preparación-de-discos-cinder-lvm-y-swift-xfs) |
| **Usuario / Privilegios** | `administrador` (`sudo` para LVM, `parted` y `mkfs.xfs`; usuario estándar en `venv-kolla` para `kolla-genpwd`) |
| **Comando(s)** | `lsblk`, `pvcreate /dev/sdb`, `vgcreate cinder-volumes /dev/sdb`, `vgs`, `parted` + `mkfs.xfs` en `sdc`/`sdd`/`sde`, `lsblk -o NAME,SIZE,PARTLABEL,FSTYPE,LABEL`, `nano /etc/kolla/globals.yml`, `kolla-genpwd`, `chmod 600 /etc/kolla/passwords.yml`, `ls -l /etc/kolla/passwords.yml` |
| **Versión relevante** | `lvm2 2.03.16`, `parted 3.6`, `xfsprogs 6.6.0`, `kolla-ansible 18.8.1` |

## Salida real (sin editar)

```text
(venv-kolla) administrador@lab-aio:~$ lsblk
NAME    MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda       8:0    0   64G  0 disk
├─sda1    8:1    0   63G  0 part /
├─sda14   8:14   0    4M  0 part
├─sda15   8:15   0  106M  0 part /boot/efi
└─sda16 259:0    0  913M  0 part /boot
sdb       8:16   0  256G  0 disk
sdc       8:32   0  256G  0 disk
sdd       8:48   0  256G  0 disk
sde       8:64   0  256G  0 disk
sr0      11:0    1   64K  1 rom
(venv-kolla) administrador@lab-aio:~$ sudo pvcreate /dev/sdb
  Physical volume "/dev/sdb" successfully created.
(venv-kolla) administrador@lab-aio:~$ sudo vgcreate cinder-volumes /dev/sdb
  Volume group "cinder-volumes" successfully created
(venv-kolla) administrador@lab-aio:~$ sudo vgs
  VG             #PV #LV #SN Attr   VSize    VFree
  cinder-volumes   1   0   0 wz--n- <256.00g <256.00g
(venv-kolla) administrador@lab-aio:~$ index=0
for d in sdc sdd sde; do
    sudo parted "/dev/${d}" -s -- mklabel gpt mkpart KOLLA_SWIFT_DATA 1 -1
    sudo mkfs.xfs -f -L "d${index}" "/dev/${d}1"
    (( index++ ))
done
meta-data=/dev/sdc1              isize=512    agcount=4, agsize=16777088 blks
         =                       sectsz=4096  attr=2, projid32bit=1
         =                       crc=1        finobt=1, sparse=1, rmapbt=1
         =                       reflink=1    bigtime=1 inobtcount=1 nrext64=0
data     =                       bsize=4096   blocks=67108352, imaxpct=25
         =                       sunit=0      swidth=0 blks
naming   =version 2              bsize=4096   ascii-ci=0, ftype=1
log      =internal log           bsize=4096   blocks=32767, version=2
         =                       sectsz=4096  sunit=1 blks, lazy-count=1
realtime =none                   extsz=4096   blocks=0, rtextents=0
Discarding blocks...Done.
meta-data=/dev/sdd1              isize=512    agcount=4, agsize=16777088 blks
         =                       sectsz=4096  attr=2, projid32bit=1
         =                       crc=1        finobt=1, sparse=1, rmapbt=1
         =                       reflink=1    bigtime=1 inobtcount=1 nrext64=0
data     =                       bsize=4096   blocks=67108352, imaxpct=25
         =                       sunit=0      swidth=0 blks
naming   =version 2              bsize=4096   ascii-ci=0, ftype=1
log      =internal log           bsize=4096   blocks=32767, version=2
         =                       sectsz=4096  sunit=1 blks, lazy-count=1
realtime =none                   extsz=4096   blocks=0, rtextents=0
Discarding blocks...Done.
meta-data=/dev/sde1              isize=512    agcount=4, agsize=16777088 blks
         =                       sectsz=4096  attr=2, projid32bit=1
         =                       crc=1        finobt=1, sparse=1, rmapbt=1
         =                       reflink=1    bigtime=1 inobtcount=1 nrext64=0
data     =                       bsize=4096   blocks=67108352, imaxpct=25
         =                       sunit=0      swidth=0 blks
naming   =version 2              bsize=4096   ascii-ci=0, ftype=1
log      =internal log           bsize=4096   blocks=32767, version=2
         =                       sectsz=4096  sunit=1 blks, lazy-count=1
realtime =none                   extsz=4096   blocks=0, rtextents=0
Discarding blocks...Done.
(venv-kolla) administrador@lab-aio:~$ lsblk -o NAME,SIZE,PARTLABEL,FSTYPE,LABEL
NAME     SIZE PARTLABEL        FSTYPE      LABEL
sda       64G
├─sda1    63G                  ext4        cloudimg-rootfs
├─sda14    4M
├─sda15  106M                  vfat        UEFI
└─sda16  913M                  ext4        BOOT
sdb      256G                  LVM2_member
sdc      256G
└─sdc1   256G KOLLA_SWIFT_DATA xfs         d0
sdd      256G
└─sdd1   256G KOLLA_SWIFT_DATA xfs         d1
sde      256G
└─sde1   256G KOLLA_SWIFT_DATA xfs         d2
sr0       64K
(venv-kolla) administrador@lab-aio:~$ nano /etc/kolla/globals.yml
(venv-kolla) administrador@lab-aio:~$ kolla-genpwd
WARNING: Passwords file "/etc/kolla/passwords.yml" is world-readable. The permissions will be changed.
(venv-kolla) administrador@lab-aio:~$ chmod 600 /etc/kolla/passwords.yml
(venv-kolla) administrador@lab-aio:~$ ls -l /etc/kolla/passwords.yml
-rw------- 1 administrador administrador 37672 Dec 23 17:48 /etc/kolla/passwords.yml
```

## Interpretación y comprobación

- **Cinder (Paso 5.1):** volumen físico `/dev/sdb` y grupo de volúmenes `cinder-volumes` creados correctamente (`<256.00g` libres).
- **Swift (Paso 5.2):** los tres discos dedicados `sdc`, `sdd`, `sde` quedaron particionados en GPT con `PARTLABEL=KOLLA_SWIFT_DATA`, formateados en `xfs` y etiquetados como `d0`, `d1` y `d2` (decisión de 3 discos / 3 réplicas).
- **Paso 6 (`globals.yml`):** se editó interactivamente con `nano /etc/kolla/globals.yml`, por lo que su contenido no aparece en esta salida; queda pendiente archivar la evidencia retroactiva de solo lectura del contenido de `/etc/kolla/globals.yml` (sin secretos) y la prueba de disponibilidad de registros del Paso 6 (`<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`).
- **Paso 7 (`passwords.yml`):** `kolla-genpwd` generó `/etc/kolla/passwords.yml` y `chmod 600` lo restringió a `-rw-------` (sin volcar su contenido).
