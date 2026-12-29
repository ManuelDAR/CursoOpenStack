# Scripts

Utilidades reproducibles del proyecto. **Ningún script contiene credenciales ni datos personales.**

---

## Estructura prevista y actual

```text
scripts/
├── 03-preflight-kolla.sh             ← [READ-ONLY] preflight dbus y Docker (M2-2 Paso 7.5)
├── setup/
│   ├── 01-verificar-hardware.sh      ← lectura de información, sin modificaciones
│   ├── 02-verificar-kvm.sh           ← [MODIFICA] requiere chmod +x y sudo: KVM + QEMU CirrOS + informe
│   └── 03-preparar-nodo.sh           ← prerrequisitos (requiere autorización)
├── hyperv/
│   ├── 01-verificar-host.ps1         ← [READ-ONLY] interactivo: host Hyper-V + aprobar advertencias + informe
│   ├── 01-creacion-de-conmutadores.ps1 ← [MODIFICA] interactivo: conservar/eliminar/recrear redes del lab + informe
│   ├── 02-crear-vms-lab.ps1          ← [DESTRUCTIVO-POTENCIAL] interactivo: recursos AIO + modos cloud-init + informe
│   └── 03-inventario-vm.ps1          ← [READ-ONLY] interactivo: selector de VM + inventario técnico + informe
├── openstack/
│   ├── 01-cargar-rc.example.sh       ← plantilla de carga del archivo RC
│   ├── 02-listar-servicios.sh        ← estado de todos los servicios
│   └── 03-verificar-endpoints.sh     ← comprobación del catálogo de Keystone
└── utils/
    └── registrar-version.sh          ← vuelca versiones a la matriz
```

## Convenciones obligatorias

| Convención | Motivo |
|---|---|
| Todo script bash empieza con `#!/usr/bin/env bash` y `set -euo pipefail` | Fallar rápido y sin errores silenciosos; debe pasar `shellcheck` |
| Todo script está comentado y usa cabecera estándar | El objetivo es aprender, no solo ejecutar |
| Ningún script toma decisiones destructivas sin confirmación explícita | Seguridad de los datos |
| Los scripts que modifican el sistema llevan `--dry-run` (bash) o `-WhatIf` (PowerShell) por defecto | Permitir revisión antes de ejecutar |
| Los scripts de solo lectura se marcan como `[READ-ONLY]` en su cabecera | Claridad sobre el impacto |
| Sin rutas personales, datos del autor, modelo de equipo ni fabricante fijo de CPU | Portabilidad entre host de laboratorio (Intel) y (AMD) |
| Todo script debe estar enlazado desde la guía del paso que automatiza | Evitar scripts huérfanos o duplicados |

## Política de seguridad y formato de informes generados por scripts

Todo script que escriba un informe en Markdown debe cumplir **todas** las reglas siguientes:

1. **Prefijo `local-` obligatorio por defecto:** ningún script escribe directamente un archivo
   versionable. El archivo se guarda con prefijo **`local-`** (excluido por `.gitignore`, p. ej.
   `evidencias/2026.1/local-2026-12-26_10-15-00_<paso>_<nodo>.md`) para que el autor lo revise,
   complete la interpretación y lo renombre manualmente antes de versionarlo.
2. **Nunca sobrescribir informes existentes:** el nombre incluye fecha ISO y hora
   (`AAAA-MM-DD_HH-MM-SS`) y el script debe **fallar** si el archivo destino ya existe.
3. **Plantilla estándar sin autointerpretación:** el informe sigue la plantilla de
   [`evidencias/README.md`](../evidencias/README.md) (cabecera + salida real en ` ```text ` +
   sección `## Interpretación`). El script rellena únicamente cabecera y salida; la interpretación
   queda como **«Pendiente de completar por el autor»**.
4. **Enmascarado declarado:** si un comando puede exponer secretos o datos del equipo, el script lo
   sustituye o enmascara dejando constancia explícita (`[valor enmascarado por el script]`).

### Comandos riesgosos y medidas de protección en informes

| Comando o fuente riesgosa | Qué puede filtrar | Sustitución o enmascarado obligatorio |
|---|---|---|
| `openstack token issue` | Token activo de Keystone (`id` / `X-Auth-Token`) | Usar `openstack token issue -c expires -c project_id -c user_id` o enmascarar el campo `id` (`[valor enmascarado por el script]`) |
| `cat /etc/kolla/passwords.yml`, `admin-openrc.sh`, `clouds.yaml` | Contraseñas de servicios, BD, RabbitMQ y credenciales de administrador | **Prohibido** volcar su contenido en informes; comprobar solo permisos con `ls -l` y `stat -c '%a %U:%G %n'` |
| `docker inspect`, `docker exec … env`, `env`, `printenv` | Variables de entorno con contraseñas, tokens o claves de servicio | Prohibir `env` completo en informes; en `docker info` usar `--format` limitado a campos técnicos seguros |
| `cat ~/.ssh/id_*` | Claves privadas SSH | **Prohibido**; usar solo `ls -l ~/.ssh/` o huella pública `ssh-keygen -lf` |
| `Get-ComputerInfo`, `Win32_Processor`, `Get-VM` (`ComputerName`, `Path`), `whoami`, `$env:USERPROFILE`, `$HOME` | Nombre real del equipo (`DESKTOP-…`), modelo exacto de CPU, usuario de Windows/Linux y rutas personales (`C:\Users\…`) | Enmascarar en el informe (`[valor enmascarado por el script]`), usar `host de laboratorio (Intel)` o `(AMD)` y resolver rutas relativas al repositorio |
| `ip addr`, `curl` hacia servicios externos | Direcciones IP públicas reales o cabeceras con correo/cuenta personal | Revisar manualmente todo archivo `local-*` antes de retirar el prefijo `local-` |

## Cabecera estándar (bash)

```bash
#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# Script:    03-preflight-kolla.sh
# Módulo:    M2-2 · Paso 7.5
# Impacto:   [READ-ONLY] Solo lectura, no modifica nada
# Uso:       ./scripts/03-preflight-kolla.sh --phase pre
# Requisito: VM Linux del laboratorio
# Estado:    🟦 PROPUESTO — no ejecutado
# ─────────────────────────────────────────────────────────────
```

## Cabecera estándar (PowerShell, etapa Hyper-V)

```powershell
# ─────────────────────────────────────────────────────────────
# Script:     01-verificar-host.ps1
# Módulo:     M2-1 · Host Hyper-V
# Impacto:    [READ-ONLY] Solo lectura, no modifica nada
# Uso:        .\01-verificar-host.ps1
# Requisito:  Host de laboratorio Windows con Hyper-V
# Estado:     🟦 PROPUESTO — no ejecutado
# Ejecuta en: Host de laboratorio Windows · PowerShell como administrador
# ─────────────────────────────────────────────────────────────
```

---

## Inventario y estado de scripts (OpenStack 2026.1)

Todos los scripts activos muestran salida formateada en consola (`Format-List`/`Format-Table | Out-Host`
en PowerShell o salida estándar en Bash) y generan automáticamente un informe Markdown en
`evidencias/2026.1/` con prefijo `local-` (excluido por `.gitignore`), fecha/hora ISO, sin
sobrescritura, con datos sensibles enmascarados y sección `## Interpretación` pendiente para el
autor. Los cuatro scripts de `scripts/hyperv/` son **interactivos por defecto** (con opción
`-NonInteractive` y simulación segura por defecto en los que modifican recursos).

| Script | Dónde se ejecuta | Qué hace | Impacto | Informe en `evidencias/2026.1/` | Guía o paso | Estado |
|---|---|---|---|---|---|---|
| [`scripts/setup/02-verificar-kvm.sh`](setup/02-verificar-kvm.sh) | VM Linux (`lab-aio`, **`sudo` + `chmod +x`**) | Instala `cpu-checker`, `qemu-system-x86` y `curl`; comprueba CPU (`vmx`/`svm`, Intel o AMD), `/dev/kvm`, `lsmod`, `kvm-ok`, descarga CirrOS 0.6.2 con `MD5SUMS` y ejecuta prueba real `qemu-system-x86_64 -accel kvm -nic none` sin TCG | `MODIFICA` (instala paquetes APT; requiere `sudo`) | `local-<ts>_m2-1-01_kvm-anidado_<nodo>.md` | [Lab M2-1-01](../labs/m2-entorno/m2-1-01-verificacion-kvm-anidado/README.md#opción-a--ejecución-automatizada-scriptssetup02-verificar-kvmsh) | 🟩 Verificado ([2026-12-27](../evidencias/2026.1/2026-12-27_m2-1-01_kvm-anidado_lab-aio.md)) |
| [`scripts/03-preflight-kolla.sh`](03-preflight-kolla.sh) | VM Linux (`lab-aio`) | Comprueba `dbus` y estado de Docker antes (`--phase pre`) y después (`--phase post`) de `bootstrap-servers` | `SOLO LECTURA` | `local-<ts>_m2-2-paso7-5_preflight-dbus-docker-<fase>_<nodo>.md` | [M2-2 Paso 7.5](../docs/02-laboratorio/m2-2-aio-hyperv.md#paso-75--preflight-de-dbus-y-docker-antes-y-después-de-bootstrap-servers) | 🟦 Propuesto |
| [`scripts/hyperv/01-verificar-host.ps1`](hyperv/01-verificar-host.ps1) | Host Windows 10/11 (PS admin) | Verifica Windows, módulo/servicios Hyper-V, CPU/RAM/SLAT (Intel o AMD), versiones VM, configuración del host, VMs, switches, `Get-NetNat` y virtualización anidada; permite **aprobar advertencias no bloqueantes** interactivamente (separando pendientes y aprobadas) | `SOLO LECTURA` | `local-<ts>_m2-1_host-hyperv_host-windows.md` | [M2-1 §A.1](../docs/02-laboratorio/m2-1-host-hyperv.md#a1-comprobaciones-iniciales-de-solo-lectura) | 🟩 Verificado ([2026-12-27](../evidencias/2026.1/2026-12-27_m2-1_host-hyperv_host-windows.md)) |
| [`scripts/hyperv/01-creacion-de-conmutadores.ps1`](hyperv/01-creacion-de-conmutadores.ps1) | Host Windows 10/11 (PS admin) | Revisa únicamente las redes del laboratorio (`lab-mgmt`, `lab-provider`, `lab-nat`): si ya existen, muestra solo sus detalles y pregunta si deseas **`[C]` conservarlas**, **`[E]` eliminarlas** (`ELIMINAR`) o **`[R]` recrearlas** (`RECREAR`); si no existen, permite simular (`[S]`) o crearlas (`[A]` + `CREAR`) | `MODIFICA / DESTRUCTIVO` (simulación/conservar por defecto) | `local-<ts>_m2-1_switches-nat_host-windows.md` | [M2-1 §A.3](../docs/02-laboratorio/m2-1-host-hyperv.md#a3-conmutadores-virtuales-y-red-nat-del-laboratorio) | 🟩 Verificado ([2026-12-27](../evidencias/2026.1/2026-12-27_m2-1_switches-nat_host-windows.md)) |
| [`scripts/hyperv/02-crear-vms-lab.ps1`](hyperv/02-crear-vms-lab.ps1) | Host Windows 10/11 (PS admin) | Asistente interactivo de recursos (muestra RAM/vCPU del host, pide RAM estática, vCPU, Cinder y Swift opcional) con **3 modos de disco OS** (vacío ISO, copia/redimensionado de plantilla VHDX `cloud-init` + `seed.iso`, o diferido para adjuntar/exponer el disco `cloud-init` después); simula por defecto (`[S]`) y exige `CREAR` para aplicar | `DESTRUCTIVO` (simulación por defecto) | `local-<ts>_m2-1_creacion-vm-<vm>_host-windows.md` | [M2-1 §A.5](../docs/02-laboratorio/m2-1-host-hyperv.md#a5-creación-y-configuración-de-la-vm-generación-2-anidación-y-red) | 🟩 Verificado ([2026-12-27](../evidencias/2026.1/2026-12-27_m2-1_creacion-vm-lab-aio_host-windows.md)) |
| [`scripts/hyperv/03-inventario-vm.ps1`](hyperv/03-inventario-vm.ps1) | Host Windows 10/11 (PS admin) | Selector interactivo numerado de VMs (si omites `-VMName`) e inventario completo (RAM, vCPU, anidación, VHDX, NIC/MAC spoofing, firmware, servicios de integración y checkpoints) con host, rutas personales y MAC enmascarados | `SOLO LECTURA` | `local-<ts>_m2-1_inventario-vm-<vm>_host-windows.md` | [M2-1 §A.5](../docs/02-laboratorio/m2-1-host-hyperv.md#a5-creación-y-configuración-de-la-vm-generación-2-anidación-y-red) | 🟦 Propuesto |
| `scripts/setup/01-verificar-hardware.sh`, `03-preparar-nodo.sh`, `scripts/openstack/*`, `scripts/utils/*` | VM / nodos Linux | Utilidades de fases E2b, E2c y E3–E6 | — | — | E2b / E2c / E3 | ⏳ Pendientes |

> Ningún script se marca 🟩 Verificado hasta que pase las comprobaciones de calidad y seguridad
> y su salida real esté archivada y validada en `evidencias/2026.1/`.
