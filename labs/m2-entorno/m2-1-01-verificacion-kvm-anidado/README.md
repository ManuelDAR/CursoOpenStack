# Lab M2-1-01 · Verificación obligatoria de KVM anidado

> 🟨 **Estado: parcial (comprobaciones de kernel archivadas; prueba de arranque QEMU pendiente).**
> Forma parte de la fase **E2a** ([M2-1 · Host Hyper-V](../../../docs/02-laboratorio/m2-1-host-hyperv.md)
> y Paso 3 de [M2-2 · Todo en uno sobre Hyper-V](../../../docs/02-laboratorio/m2-2-aio-hyperv.md)).
> Es la **fuente única de comandos de verificación KVM** del repositorio y una **puerta bloqueante**:
> sin completar tanto las comprobaciones de kernel como el arranque real de QEMU con aceleración
> KVM forzada (y archivar ambas evidencias en [evidencias/m2/](../../../evidencias/m2/README.md)),
> no despliegues OpenStack.

| Campo | Descripción |
|---|---|
| **Objetivo** | Demostrar que la VM Linux sobre Hyper-V expone aceleración KVM por hardware (Intel VT-x o AMD-V) y arranca una instancia real con aceleración KVM forzada, sin retroceso silencioso a emulación por software (TCG) |
| **Conocimientos necesarios** | [M0](../../../docs/01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md#kvm-qemu-y-libvirt) (KVM, QEMU, libvirt) y [M2-1](../../../docs/02-laboratorio/m2-1-host-hyperv.md) |
| **Requisitos** | VM Linux soportada por Kolla-Ansible 2024.1 (Ubuntu 22.04 LTS o Ubuntu 24.04 LTS) con 2 NIC (`lab-mgmt`, `lab-provider`), virtualización anidada expuesta con la VM apagada (`-ExposeVirtualizationExtensions $true`), memoria estática y suplantación de direcciones MAC |
| **Arquitectura** | Una VM Generación 2 sobre un **host de laboratorio (Intel)** (`VT-x`/`vmx`/`kvm_intel`) o un **host de laboratorio (AMD)** (`AMD-V`/`svm`/`kvm_amd`); el host puede cambiar entre ejecuciones |
| **Procedimiento** | 1. Comprobar extensión de CPU, `/dev/kvm`, módulos del kernel y `kvm-ok`. 2. Descargar CirrOS 0.6.2 y verificar integridad con `MD5SUMS`. 3. Arrancar QEMU con `-accel kvm` (sin retroceso a TCG), medir el tiempo hasta `cirros login:`, consultar `info kvm` e `info accelerators` en el monitor de QEMU y apagar limpiamente. 4. Archivar ambas evidencias en `evidencias/m2/`. |
| **Resultado esperado** | Evidencia de kernel ([`2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`](../../../evidencias/m2/2026-12-23_m2-1-01_kvm-anidado_lab-aio.md)) y evidencia de arranque QEMU (`<AAAA-MM-DD>_m2-1-01_arranque-qemu-kvm_lab-aio.md`) confirmando `kvm support: enabled` |
| **Comprobaciones** | Consulta los bloques de comandos y comprobaciones esperadas más abajo |
| **Problemas frecuentes** | Si falla alguna comprobación, recuerda que Microsoft no soporta oficialmente otros hipervisores dentro de Hyper-V; documenta la incidencia en `evidencias/m2/` sin ocultarla |

---

## Parte 1 · Comprobaciones de CPU, `/dev/kvm`, módulos y `kvm-ok`

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** usuario estándar (`sudo` solo para
> instalar `cpu-checker`) · **Evidencia archivada:**
> [`2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`](../../../evidencias/m2/2026-12-23_m2-1-01_kvm-anidado_lab-aio.md).

```bash
# 🟨 EJECUTADO (parte 1) — comandos de verificación de kernel KVM (válidos en host Intel o AMD)
lscpu | grep -i virtualization
grep -Ec '(vmx|svm)' /proc/cpuinfo
ls -l /dev/kvm
lsmod | grep -E '^kvm'
sudo apt update && sudo apt install -y cpu-checker
kvm-ok
```

### Resultado esperado (ambas variantes de fabricante)

- `lscpu | grep -i virtualization`: muestra `Virtualization: VT-x` (host de laboratorio Intel) o
  `Virtualization: AMD-V` (host de laboratorio AMD).
- `grep -Ec '(vmx|svm)' /proc/cpuinfo`: devuelve un entero mayor que `0` (coincidente con los vCPU
  o hilos expuestos a la VM).
- `ls -l /dev/kvm`: existe el dispositivo de carácter con propietario `root` y grupo `kvm`.
- `lsmod | grep -E '^kvm'`: muestra `kvm` junto con **`kvm_intel`** (host Intel) o **`kvm_amd`**
  (host AMD).
- `kvm-ok`: imprime `INFO: /dev/kvm exists` y `KVM acceleration can be used`.

---

## Parte 2 · Prueba de arranque real con aceleración KVM forzada (QEMU + CirrOS)

> **Se ejecuta en:** VM Linux (`lab-aio`) · **Privilegios:** `sudo` para instalar `qemu-system-x86`
> (y para ejecutar QEMU si tu usuario aún no pertenece al grupo `kvm`) · **Evidencia esperada:**
> `evidencias/m2/<AAAA-MM-DD>_m2-1-01_arranque-qemu-kvm_lab-aio.md`.

Opciones contrastadas en la documentación oficial de QEMU
([invocation](https://www.qemu.org/docs/master/system/invocation.html) y
[monitor](https://www.qemu.org/docs/master/system/monitor.html), consultadas el 2026-12-24):

- **`-accel kvm`** (en solitario, **sin** `:tcg`): fuerza el acelerador KVM; según la documentación
  de QEMU, solo se intenta un segundo acelerador si se especifica una lista (`kvm:tcg`). Al indicar
  únicamente `kvm`, QEMU **falla de forma explícita** si KVM no está operativo, impidiendo un
  retroceso silencioso a emulación TCG.
- **`-cpu host`**: expone las características del procesador anfitrión (funciona en Intel y AMD).
- **`-drive file=...,if=virtio,format=qcow2,snapshot=on`**: arranca la imagen CirrOS en modo
  instantánea temporal (`snapshot=on`) sin modificar el archivo descargado.
- **`-nographic`**: desactiva salida gráfica y multiplexa la consola serie del invitado con el
  monitor interactivo de QEMU sobre el terminal (`Ctrl+A` y luego `c` alterna entre ambos).

### 2.1 Instalar QEMU, descargar CirrOS 0.6.2 y comprobar integridad

> **Nota sobre integridad (verificada el 2026-12-24):** el servidor oficial
> `https://download.cirros-cloud.net/0.6.2/` (y el lanzamiento `0.6.2` en GitHub) publican
> **`MD5SUMS`** (no existe `SHA256SUMS`; devuelve `404`). Se verifica contra `MD5SUMS` oficial y
> se registra además el `sha256sum` local en la evidencia.

```bash
# 🟦 PROPUESTO — preparar directorio temporal, instalar QEMU y verificar integridad de CirrOS
sudo apt update && sudo apt install -y qemu-system-x86 curl

mkdir -p /tmp/test-kvm
cd /tmp/test-kvm

curl -fsSLO https://download.cirros-cloud.net/0.6.2/cirros-0.6.2-x86_64-disk.img
curl -fsSLO https://download.cirros-cloud.net/0.6.2/MD5SUMS

# Comprobación de integridad contra el archivo oficial MD5SUMS
# (debe mostrar: cirros-0.6.2-x86_64-disk.img: OK)
grep ' cirros-0.6.2-x86_64-disk.img$' MD5SUMS | md5sum -c -
sha256sum cirros-0.6.2-x86_64-disk.img
```

### 2.2 Arrancar con `-accel kvm`, medir arranque, consultar `info kvm` y apagar limpiamente

Si tu usuario no pertenece al grupo `kvm`, ejecuta `qemu-system-x86_64` con `sudo` (o añade tu
usuario con `sudo usermod -aG kvm "$USER"` y abre una nueva sesión).

```bash
# 🟦 PROPUESTO — arranque con aceleración KVM forzada (falla explícitamente si KVM no funciona)
# Anota la marca temporal inicial para medir el tiempo exacto hasta el prompt `cirros login:`
date -u '+Inicio UTC: %Y-%m-%dT%H:%M:%SZ'

time sudo qemu-system-x86_64 \
    -accel kvm \
    -cpu host \
    -m 256 \
    -drive file=/tmp/test-kvm/cirros-0.6.2-x86_64-disk.img,if=virtio,format=qcow2,snapshot=on \
    -nographic
```

**Secuencia interactiva durante la ejecución (capturar toda la sesión para la evidencia):**

1. **Medir el tiempo hasta el prompt `cirros login:`:** al aparecer `cirros login:`, inicia sesión
   con las credenciales por defecto de CirrOS (`cirros` / `gocubsgo`) y ejecuta dentro del invitado
   `cat /proc/uptime` (el primer número indica los segundos exactos transcurridos desde el arranque
   del kernel del invitado).
2. **Comprobar el acelerador en el monitor de QEMU:** pulsa **`Ctrl+A`**, suelta ambas teclas y
   pulsa **`c`** para pasar al prompt `(qemu)`. Ejecuta:

   ```text
   info kvm
   info accelerators
   ```

   **Salida esperada (contrastada en la documentación de QEMU):**
   - `info kvm` → **`kvm support: enabled`**
   - `info accelerators` → incluye **`[kvm]`** entre corchetes (indica que `kvm` es el acelerador
     activo, **no** `[tcg]`).
3. **Cierre limpio:**
   - Opción recomendada (apagado limpio del invitado): vuelve a la consola serie pulsando **`Ctrl+A`**
     y luego **`c`**, y ejecuta **`sudo poweroff`** dentro de CirrOS; QEMU terminará limpiamente y
     `time` mostrará el tiempo total real.
   - Alternativa desde el monitor `(qemu)`: ejecuta **`system_powerdown`** (señal ACPI de apagado
     limpio); usa **`quit`** únicamente si el invitado no responde a ACPI.

### 2.3 Limpieza del directorio temporal

```bash
# 🟦 PROPUESTO — eliminar archivos temporales tras archivar la evidencia
cd ~
rm -rf /tmp/test-kvm
```

---

## Problemas frecuentes y soluciones

| Síntoma | Causa probable | Solución |
|---|---|---|
| `grep -Ec '(vmx\|svm)'` devuelve `0` | Virtualización anidada no expuesta en Hyper-V o deshabilitada en BIOS/UEFI | Apaga la VM y ejecuta `Set-VMProcessor -VMName <vm> -ExposeVirtualizationExtensions $true` en Windows |
| `Could not access KVM kernel module: Permission denied` | Usuario fuera del grupo `kvm` | Ejecuta QEMU con `sudo` o añade tu usuario al grupo `kvm` (`sudo usermod -aG kvm "$USER"`) |
| `failed to initialize kvm: No such file or directory` | Módulo `kvm_intel` o `kvm_amd` no cargado o anidación inactiva | Comprueba `lsmod \| grep -E '^kvm'`, `dmesg \| grep -i kvm` y la configuración de la VM en Hyper-V; **no** cambies a `-accel tcg` |
| `md5sum -c` devuelve `FAILED` | Descarga corrupta o truncada de CirrOS | Elimina el `.img` en `/tmp/test-kvm` y repite `curl -fsSLO` |
| Arranque bloqueado o fallo persistente de KVM en Hyper-V | Microsoft no soporta oficialmente hipervisores distintos de Hyper-V en anidación | No continúes con el despliegue de OpenStack; registra la incidencia completa en `evidencias/m2/` y en [Pendientes](../../../docs/00-requisitos-y-versiones.md#9-pendientes-y-suposiciones) |
