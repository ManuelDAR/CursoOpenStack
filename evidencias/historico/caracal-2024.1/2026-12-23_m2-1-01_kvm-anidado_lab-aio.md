# Evidencia: M2-1-01 · Verificación de KVM anidado en la VM (`lab-aio`)

| Campo | Valor |
|---|---|
| **Fecha** | 2026-12-23 |
| **Nodo / Entorno** | `lab-aio` (Perfil A; en el prompt aún aparece el hostname inicial de la imagen cloud `00-os-ubuntuserver2404-aio` previo al cambio de nombre del Paso 2) · ejecutado sobre host de laboratorio (Intel) |
| **Módulo / Laboratorio** | M2-1 / M2-2 Paso 3 / [Lab M2-1-01](../../labs/m2-entorno/m2-1-01-verificacion-kvm-anidado/README.md) |
| **Usuario / Privilegios** | `administrador` (estándar) |
| **Comando(s)** | `lscpu \| grep -i virtualization`, `grep -Ec '(vmx\|svm)' /proc/cpuinfo`, `ls -l /dev/kvm`, `lsmod \| grep -E '^kvm'`, `kvm-ok` |
| **Versión relevante** | Ubuntu 24.04.5 LTS (`noble`) · Hyper-V Generación 2 (versión de configuración `12.0`) |

## Salida real (sin editar)

```text
administrador@00-os-ubuntuserver2404-aio:~$ lscpu | grep -i virtualization
Virtualization:                          VT-x
Virtualization type:                     full
administrador@00-os-ubuntuserver2404-aio:~$ grep -Ec '(vmx|svm)' /proc/cpuinfo
20
administrador@00-os-ubuntuserver2404-aio:~$ ls -l /dev/kvm
crw-rw---- 1 root kvm 10, 232 Dec 23 16:47 /dev/kvm
administrador@00-os-ubuntuserver2404-aio:~$ lsmod | grep -E '^kvm'
kvm_intel             487424  0
kvm                  1404928  1 kvm_intel
administrador@00-os-ubuntuserver2404-aio:~$ kvm-ok
INFO: /dev/kvm exists
KVM acceleration can be used
```

## Interpretación y comprobación

- **Extensiones de virtualización expuestas:** `lscpu` muestra `Virtualization: VT-x` y `grep -Ec '(vmx|svm)' /proc/cpuinfo` devuelve `20` (correspondiente a un host de laboratorio Intel; en un host de laboratorio AMD se esperarían `AMD-V`, `svm` y `kvm_amd`).
- **Módulos y dispositivo de kernel:** `/dev/kvm` existe (`root:kvm`, `10, 232`) y están cargados `kvm` y `kvm_intel` (en host AMD: `kvm` y `kvm_amd`).
- **Comprobación `kvm-ok`:** confirma `INFO: /dev/kvm exists` y `KVM acceleration can be used`.
- **Pendiente para cerrar completamente Lab M2-1-01:** falta archivar la prueba activa de arranque con QEMU forzando `-accel kvm` y la consulta `info kvm` en el monitor de QEMU (`<AAAA-MM-DD>_m2-1-01_arranque-qemu-kvm_lab-aio.md`).
