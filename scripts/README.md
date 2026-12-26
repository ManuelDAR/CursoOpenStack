# Scripts

Utilidades reproducibles del proyecto. **Ningún script contiene credenciales ni datos personales.**

---

## Estructura prevista y actual

```text
scripts/
├── 03-preflight-kolla.sh             ← [READ-ONLY] preflight dbus y Docker (M2-2 Paso 7.5)
├── setup/
│   ├── 01-verificar-hardware.sh      ← lectura de información, sin modificaciones
│   ├── 02-verificar-kvm.sh           ← comprobación de capacidad de virtualización
│   └── 03-preparar-nodo.sh           ← prerrequisitos (requiere autorización)
├── hyperv/
│   ├── 01-verificar-host.ps1         ← [READ-ONLY] host Hyper-V
│   ├── 01-verificar-host-corregido.ps1 ← [en revisión — propuesta: fusionar]
│   ├── 01-creacion-de-conmutadores.ps1 ← [en revisión — propuesta: eliminar]
│   ├── 02-crear-vms-lab.ps1          ← [DESTRUCTIVO-POTENCIAL] -WhatIf por defecto
│   └── 03-inventario-vm.ps1          ← [en revisión — propuesta: conservar tras refactorizar]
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
   `evidencias/m2/local-2026-12-24_10-15-00_<paso>_<nodo>.md`) para que el autor lo revise,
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

## Inventario y revisión de scripts existentes (Ronda 4)

> **Nota:** no se ha eliminado ningún script automáticamente. Los scripts marcados como *fusionar*
> o *eliminar* quedan a la espera de confirmación explícita del autor antes de aplicar cambios o
> `git rm`.

| Script | Dónde se ejecuta | Qué hace | Impacto | ¿Genera informe en `evidencias/`? | Guía o paso | Estado | Recomendación | Motivo |
|---|---|---|---|---|---|---|---|---|
| [`scripts/03-preflight-kolla.sh`](03-preflight-kolla.sh) | VM Linux (`lab-aio`) | Comprueba `dbus` y estado de Docker antes (`--phase pre`) y después (`--phase post`) de `bootstrap-servers` | `SOLO LECTURA` | Sí, con prefijo `local-`, fecha/hora ISO, sin sobrescritura y plantilla estándar | [M2-2 Paso 7.5](../docs/02-laboratorio/m2-2-aio-hyperv.md#paso-75--preflight-de-dbus-y-docker-antes-y-después-de-bootstrap-servers) | 🟦 Propuesto | **Conservar** | Cumple todas las convenciones (`set -euo pipefail`, sin rutas del autor, sin autointerpretación, `local-*`) |
| [`scripts/hyperv/01-verificar-host.ps1`](hyperv/01-verificar-host.ps1) | Host Windows (PS admin) | Comprueba Windows, Hyper-V, versiones VM, VMs, switches, `Get-NetNat` y virtualización anidada en consola | `SOLO LECTURA` | No (solo consola) | [M2-1 §A.1](../docs/02-laboratorio/m2-1-host-hyperv.md#a1-comprobaciones-iniciales-de-solo-lectura) | 🟦 Propuesto | **Fusionar** | Solapa con `01-verificar-host-corregido.ps1`; conviene un único script limpio que mantenga salida segura `local-*` y corrija bugs |
| [`scripts/hyperv/01-verificar-host-corregido.ps1`](hyperv/01-verificar-host-corregido.ps1) | Host Windows (PS admin) | Igual que `01-verificar-host.ps1`, añade servicios `vmms`/`vmcompute` y genera informe Markdown en `reports\hyperv\` | `SOLO LECTURA` *(escribe archivo)* | No (escribe en `reports\hyperv\` sin prefijo `local-`) | M2-1 §A.1 *(sin enlazar)* | 🟨 Ejecutado (con bugs) | **Fusionar** *(y luego eliminar duplicado)* | Duplica `01-verificar-host.ps1`; expone nombre de host y modelo de CPU; `$vmHost` sin inicializar (sección 7 vacía); `Add-ReportTable` rompe tablas Markdown (`MD056`); no usa plantilla ni `local-` |
| [`scripts/hyperv/01-creacion-de-conmutadores.ps1`](hyperv/01-creacion-de-conmutadores.ps1) | Host Windows (PS admin) | Crea switches `lab-mgmt` y `lab-provider`, asigna IPs en `vEthernet` y crea `lab-nat` | `MODIFICA` | No | M2-1 §A.3 *(sin enlazar)* | 🟨 Ejecutado *(sin `-WhatIf`)* | **Eliminar** *(tras aprobación)* | Duplica las secciones 1–2 de `02-crear-vms-lab.ps1`; no tiene `-WhatIf` por defecto ni reversión; menciona hardware concreto (`AMD Ryzen 9 5950X`) en la cabecera y el nombre en cabecera no coincide con el archivo |
| [`scripts/hyperv/02-crear-vms-lab.ps1`](hyperv/02-crear-vms-lab.ps1) | Host Windows (PS admin) | Crea switches, NAT, VM Gen 2 (anidación, memoria estática, MAC spoofing, sin *Time Sync*) y discos VHDX (`-SwiftDiskCount 3`) | `DESTRUCTIVO` (`-WhatIf` por defecto) | No | [M2-1 §A.5](../docs/02-laboratorio/m2-1-host-hyperv.md#a5-creación-y-configuración-de-la-vm-generación-2-anidación-y-red) | 🟦 Propuesto | **Conservar** | Cumple cabecera, `-WhatIf` por defecto, parámetros genéricos (`-SwiftDiskCount 3`, `-SwiftDiskSizeGB`), sin fabricante fijo ni rutas del autor |
| [`scripts/hyperv/03-inventario-vm.ps1`](hyperv/03-inventario-vm.ps1) | Host Windows (PS admin) | Inventaria una VM Hyper-V (RAM, vCPU, anidación, VHDX, NIC/MAC spoofing, servicios de integración, checkpoints) y genera informe | `SOLO LECTURA` *(escribe archivo)* | Sí, pero en ruta fija del autor y sin prefijo `local-` | [M2-1 §A.5](../docs/02-laboratorio/m2-1-host-hyperv.md#a5-creación-y-configuración-de-la-vm-generación-2-anidación-y-red) *(enlazado tras revisión)* | 🟨 Ejecutado (requiere refactor) | **Conservar** *(previa refactorización)* | No duplica otros scripts y es útil para evidencias M2-1, pero requiere corregir: ruta personal `C:\Users\<usuario>\...`, prefijo `local-`, no sobrescribir, enmascarar host, bug de `Add-Table` (`MD056`), bug de `BootOrder` y plantilla estándar |
| `scripts/setup/*`, `scripts/openstack/*`, `scripts/utils/*` | VM / nodos Linux | Utilidades de fases E2b, E2c y E3–E6 | — | — | E2b / E2c / E3 | ⏳ Pendientes | — | Se crearán al abordar esas fases |

> Ningún script se marca 🟩 Verificado hasta que pase las comprobaciones de calidad y seguridad
> y su salida real esté archivada y validada en `evidencias/`.
