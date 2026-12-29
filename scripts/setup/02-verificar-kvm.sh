#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# Script:     02-verificar-kvm.sh
# Módulo:     M2-1 / M2-2 · Lab M2-1-01 (Verificación obligatoria de KVM anidado)
# Impacto:    [MODIFICA] Instala librerías/paquetes de comprobación (cpu-checker,
#             qemu-system-x86, curl), verifica extensiones KVM y arranca una
#             instancia temporal de CirrOS 0.6.2 forzando -accel kvm (sin TCG).
#             Genera informe Markdown con prefijo local- (excluido por .gitignore)
#             y nunca sobrescribe un archivo existente.
# Privilegio: ⚠️ REQUIERE SUDO (root) para instalar paquetes APT y acceder a /dev/kvm.
#             Antes de ejecutarlo, otorga permisos de ejecución:
#               chmod +x 02-verificar-kvm.sh
#               sudo ./02-verificar-kvm.sh
# Uso:        sudo ./02-verificar-kvm.sh
#             sudo ./02-verificar-kvm.sh --node lab-aio
#             sudo ./02-verificar-kvm.sh --skip-install     (solo si los paquetes ya existen)
#             sudo ./02-verificar-kvm.sh --skip-qemu        (solo Parte 1: kernel y /dev/kvm)
#             sudo ./02-verificar-kvm.sh --no-report        (solo salida por consola)
# Requisito:  VM o nodo físico Linux (Ubuntu LTS) con acceso a Internet para APT y CirrOS.
# Plataforma: Genérica (Intel VT-x/vmx/kvm_intel o AMD-V/svm/kvm_amd; no espera un fabricante)
# Estado:     🟩 VERIFICADO — ejecutado el 2026-12-27 (Ubuntu 24.04.5 LTS);
#             actualizado con `-nic none` y limpieza ANSI de monitor tras la primera captura.
# Ejecuta en: VM Linux del laboratorio (p. ej. lab-aio)
# ─────────────────────────────────────────────────────────────

set -euo pipefail

NODE_NAME="$(hostname -s 2>/dev/null || echo 'lab-aio')"
OUTPUT_DIR=""
WRITE_REPORT="true"
SKIP_INSTALL="false"
SKIP_QEMU="false"
QEMU_TIMEOUT_SEC=120

usage() {
    cat <<'EOF'
Uso: sudo ./02-verificar-kvm.sh [opciones]

Verifica automáticamente la capacidad de virtualización KVM (Parte 1: CPU, /dev/kvm,
módulos del kernel y kvm-ok; Parte 2: descarga de CirrOS 0.6.2 con verificación MD5SUMS
y arranque real con QEMU forzando `-accel kvm`, sin retroceso a emulación TCG) y guarda
un informe Markdown con prefijo `local-`.

REQUISITO DE PRIVILEGIOS:
  Este script instala paquetes del sistema (cpu-checker, qemu-system-x86, curl) y accede
  a /dev/kvm, por lo que DEBE ejecutarse con `sudo` y permisos de ejecución:
    chmod +x 02-verificar-kvm.sh
    sudo ./02-verificar-kvm.sh

Opciones:
  --node <nombre>      Nombre lógico del nodo para el informe (por defecto: hostname actual)
  --output-dir <ruta>  Directorio donde guardar el informe local-*
                       (por defecto: <repo>/evidencias/2026.1 si existe, o directorio actual)
  --skip-install       Omite `apt-get install` (asume cpu-checker, qemu-system-x86 y curl ya instalados)
  --skip-qemu          Ejecuta solo la Parte 1 (CPU, /dev/kvm, lsmod, kvm-ok) sin arrancar QEMU
  --no-report          Mostrar salida solo por terminal sin generar archivo Markdown
  -h, --help           Mostrar esta ayuda

Notas de privacidad y seguridad:
  - Neutral al fabricante de CPU: detecta Intel (VT-x/vmx/kvm_intel) o AMD (AMD-V/svm/kvm_amd)
    sin exigir un fabricante ni exponer el modelo exacto del equipo en la cabecera del informe.
  - El informe se guarda con prefijo `local-` y marca temporal ISO; falla si ya existe.
  - Deja la sección `## Interpretación` pendiente para que la complete el autor.
EOF
}

while [[ "$#" -gt 0 ]]; do
    case "$1" in
        --node)
            if [[ "$#" -lt 2 ]]; then
                printf 'ERROR: --node requiere un nombre de nodo.\n' >&2
                exit 2
            fi
            NODE_NAME="$2"
            shift 2
            ;;
        --output-dir)
            if [[ "$#" -lt 2 ]]; then
                printf 'ERROR: --output-dir requiere una ruta.\n' >&2
                exit 2
            fi
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --skip-install)
            SKIP_INSTALL="true"
            shift
            ;;
        --skip-qemu)
            SKIP_QEMU="true"
            shift
            ;;
        --no-report)
            WRITE_REPORT="false"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            printf 'ERROR: opción no reconocida: %s\n' "$1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

# Verificar privilegios de superusuario (requeridos para instalar paquetes y /dev/kvm)
if [[ "${EUID}" -ne 0 ]]; then
    if [[ "${SKIP_INSTALL}" == "false" ]]; then
        printf 'ERROR: este script instala paquetes APT y accede a /dev/kvm; ejecútalo con sudo:\n' >&2
        printf '  chmod +x %s\n' "$0" >&2
        printf '  sudo %s\n' "$0" >&2
        exit 1
    else
        printf 'AVISO: ejecutando sin sudo (--skip-install). Si tu usuario no pertenece al grupo kvm, QEMU podría fallar.\n' >&2
    fi
fi

# Resolver directorio de salida por defecto sin rutas fijas del autor
if [[ -z "${OUTPUT_DIR}" ]]; then
    script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
    repo_root="$(cd -- "${script_dir}/../.." && pwd)"
    if [[ -d "${repo_root}/evidencias/2026.1" ]]; then
        OUTPUT_DIR="${repo_root}/evidencias/2026.1"
    elif [[ -d "${PWD}/evidencias/2026.1" ]]; then
        OUTPUT_DIR="${PWD}/evidencias/2026.1"
    else
        OUTPUT_DIR="${PWD}"
    fi
fi

TMP_OUT="$(mktemp)"
WORK_DIR=""
cleanup() {
    rm -f -- "${TMP_OUT}"
    if [[ -n "${WORK_DIR}" && -d "${WORK_DIR}" ]]; then
        rm -rf -- "${WORK_DIR}"
    fi
}
trap cleanup EXIT

run_cmd() {
    local label="$1"
    shift
    local rc=0
    {
        printf '\n=== %s ===\n' "${label}"
        printf '$ %s\n' "$*"
    } | tee -a "${TMP_OUT}"
    set +e
    "$@" 2>&1 | tee -a "${TMP_OUT}"
    rc="${PIPESTATUS[0]}"
    set -e
    printf '[exit=%d]\n' "${rc}" | tee -a "${TMP_OUT}"
    return "${rc}"
}

run_shell() {
    local label="$1"
    local cmd_str="$2"
    local rc=0
    {
        printf '\n=== %s ===\n' "${label}"
        printf '$ %s\n' "${cmd_str}"
    } | tee -a "${TMP_OUT}"
    set +e
    bash -o pipefail -c "${cmd_str}" 2>&1 | tee -a "${TMP_OUT}"
    rc="${PIPESTATUS[0]}"
    set -e
    printf '[exit=%d]\n' "${rc}" | tee -a "${TMP_OUT}"
    return "${rc}"
}

# Detectar fabricante de CPU de forma neutra sin exponer el modelo exacto en cabecera
detect_cpu_vendor() {
    local vendor_raw=""
    vendor_raw="$(awk -F: '/^vendor_id/ {gsub(/^[ \t]+/, "", $2); print $2; exit}' /proc/cpuinfo 2>/dev/null || true)"
    case "${vendor_raw}" in
        *Intel*) printf 'Intel' ;;
        *AMD*)   printf 'AMD' ;;
        *)       printf 'Intel/AMD no determinado' ;;
    esac
}

CPU_VENDOR="$(detect_cpu_vendor)"
OVERALL_OK="true"

printf '============================================================\n' | tee "${TMP_OUT}"
printf ' Lab M2-1-01 · Verificación de KVM anidado (OpenStack 2026.1)\n' | tee -a "${TMP_OUT}"
printf ' Nodo: %s · Plataforma detectada: host de laboratorio (%s)\n' "${NODE_NAME}" "${CPU_VENDOR}" | tee -a "${TMP_OUT}"
printf '============================================================\n' | tee -a "${TMP_OUT}"

# ─────────────────────────────────────────────────────────────
# 1. INSTALACION DE LIBRERIAS Y HERRAMIENTAS DE VERIFICACION
# ─────────────────────────────────────────────────────────────

if [[ "${SKIP_INSTALL}" == "false" ]]; then
    PKGS=(cpu-checker curl)
    if [[ "${SKIP_QEMU}" == "false" ]]; then
        PKGS+=(qemu-system-x86)
    fi
    run_cmd "Instalación de paquetes requeridos (${PKGS[*]})" \
        env DEBIAN_FRONTEND=noninteractive apt-get update || OVERALL_OK="false"
    run_cmd "APT install (${PKGS[*]})" \
        env DEBIAN_FRONTEND=noninteractive apt-get install -y "${PKGS[@]}" || OVERALL_OK="false"
else
    printf '\n=== Instalación de paquetes ===\nOmitida por --skip-install.\n' | tee -a "${TMP_OUT}"
fi

# ─────────────────────────────────────────────────────────────
# 2. PARTE 1 · CPU, /dev/kvm, MODULOS DEL KERNEL Y kvm-ok
# ─────────────────────────────────────────────────────────────

run_shell "Sistema operativo de la VM" "lsb_release -a 2>/dev/null || cat /etc/os-release" || true
run_shell "Virtualización expuesta por la CPU (VT-x o AMD-V)" "lscpu | grep -i virtualization || true" || true
run_shell "Conteo de hilos con bandera vmx (Intel) o svm (AMD)" "grep -Ec '(vmx|svm)' /proc/cpuinfo || true" || true
run_cmd "Dispositivo de carácter /dev/kvm" ls -l /dev/kvm || OVERALL_OK="false"
run_shell "Módulos del kernel KVM cargados (kvm + kvm_intel o kvm_amd)" "lsmod | grep -E '^kvm' || true" || true

if command -v kvm-ok >/dev/null 2>&1; then
    run_cmd "Comprobación kvm-ok" kvm-ok || OVERALL_OK="false"
else
    printf '\n=== kvm-ok ===\nERROR: kvm-ok no está instalado (paquete cpu-checker).\n' | tee -a "${TMP_OUT}"
    OVERALL_OK="false"
fi

# Evaluar indicadores básicos de Parte 1 (sin depender de un fabricante concreto)
CPU_FLAGS_COUNT="$(grep -Ec '(vmx|svm)' /proc/cpuinfo 2>/dev/null || true)"
CPU_FLAGS_COUNT="${CPU_FLAGS_COUNT:-0}"
if [[ "${CPU_FLAGS_COUNT}" -le 0 ]] || [[ ! -e /dev/kvm ]]; then
    OVERALL_OK="false"
fi

# ─────────────────────────────────────────────────────────────
# 3. PARTE 2 · PRUEBA ACTIVA DE ARRANQUE QEMU CON -accel kvm
# ─────────────────────────────────────────────────────────────

if [[ "${SKIP_QEMU}" == "false" ]]; then
    if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
        printf '\n=== Parte 2 · QEMU -accel kvm ===\nERROR: qemu-system-x86_64 no está disponible.\n' | tee -a "${TMP_OUT}"
        OVERALL_OK="false"
    elif ! command -v python3 >/dev/null 2>&1; then
        printf '\n=== Parte 2 · QEMU -accel kvm ===\nERROR: python3 no está disponible para controlar el monitor QEMU.\n' | tee -a "${TMP_OUT}"
        OVERALL_OK="false"
    elif [[ ! -e /dev/kvm ]]; then
        printf '\n=== Parte 2 · QEMU -accel kvm ===\nOMITIDA: /dev/kvm no existe; no se retrocede a emulación TCG.\n' | tee -a "${TMP_OUT}"
        OVERALL_OK="false"
    else
        WORK_DIR="$(mktemp -d /tmp/test-kvm.XXXXXX)"
        IMG_PATH="${WORK_DIR}/cirros-0.6.2-x86_64-disk.img"
        MD5_PATH="${WORK_DIR}/MD5SUMS"

        dl_ok="true"
        run_cmd "Descarga de CirrOS 0.6.2" \
            curl -fsSL -o "${IMG_PATH}" "https://download.cirros-cloud.net/0.6.2/cirros-0.6.2-x86_64-disk.img" || dl_ok="false"
        run_cmd "Descarga de MD5SUMS oficial de CirrOS 0.6.2" \
            curl -fsSL -o "${MD5_PATH}" "https://download.cirros-cloud.net/0.6.2/MD5SUMS" || dl_ok="false"

        if [[ "${dl_ok}" == "true" ]]; then
            run_shell "Comprobación de integridad contra MD5SUMS oficial" \
                "cd '${WORK_DIR}' && grep ' cirros-0.6.2-x86_64-disk.img$' MD5SUMS | md5sum -c -" || dl_ok="false"
            run_cmd "Huella SHA-256 local de CirrOS 0.6.2" sha256sum "${IMG_PATH}" || true
        fi

        if [[ "${dl_ok}" != "true" ]]; then
            printf '\n=== Parte 2 · Arranque real QEMU ===\nOMITIDA: falló la descarga o la verificación MD5 de CirrOS 0.6.2.\n' | tee -a "${TMP_OUT}"
            OVERALL_OK="false"
        else
            # Ejecutar arranque real forzando `-accel kvm` (sin `:tcg`), consultar monitor
            # (`info kvm` e `info accelerators`), medir tiempo hasta `cirros login:` y cerrar limpio.
            qemu_rc=0
            set +e
            {
                printf '\n=== Parte 2 · Arranque real QEMU con -accel kvm (sin retroceso a TCG) ===\n'
                printf '$ qemu-system-x86_64 -accel kvm -cpu host -m 256 -nic none -drive file=%s,if=virtio,format=qcow2,snapshot=on -display none -serial file:... -monitor unix:...\n' "${IMG_PATH}"
                python3 - "${IMG_PATH}" "${WORK_DIR}" "${QEMU_TIMEOUT_SEC}" <<'PYEOF'
import os
import re
import socket
import subprocess
import sys
import time

img_path = sys.argv[1]
work_dir = sys.argv[2]
timeout_sec = int(sys.argv[3])
serial_log = os.path.join(work_dir, "serial.log")
mon_sock = os.path.join(work_dir, "monitor.sock")
ansi_re = re.compile(r"\x1b\[[0-9;?]*[ -/]*[@-~]")

def clean_hmp(raw):
    # Limpiar secuencias ANSI de edición de línea emitidas por HMP y conservar solo la respuesta legible
    text = ansi_re.sub("", raw).replace("\r", "")
    lines = [ln.strip() for ln in text.splitlines() if ln.strip()]
    return "\n".join(lines)

def recv_until_prompt(sock, wait_sec=3.0):
    sock.settimeout(0.5)
    deadline = time.monotonic() + wait_sec
    chunks = []
    while time.monotonic() < deadline:
        try:
            data = sock.recv(4096)
            if not data:
                break
            chunks.append(data.decode("utf-8", errors="replace"))
            if "(qemu)" in "".join(chunks):
                break
        except socket.timeout:
            if chunks:
                break
    return clean_hmp("".join(chunks))

def send_mon(sock, cmd):
    sock.sendall((cmd + "\n").encode("ascii"))
    time.sleep(0.3)
    return recv_until_prompt(sock, wait_sec=4.0)

# `-nic none` evita que QEMU adjunte la NIC SLIRP por defecto (10.0.2.15), cuya ruta
# provoca timeouts TCP largos de CirrOS intentando contactar 169.254.169.254 (metadatos).
cmd = [
    "qemu-system-x86_64",
    "-accel", "kvm",
    "-cpu", "host",
    "-m", "256",
    "-nic", "none",
    "-drive", f"file={img_path},if=virtio,format=qcow2,snapshot=on",
    "-display", "none",
    "-serial", f"file:{serial_log}",
    "-monitor", f"unix:{mon_sock},server,nowait",
]

t0 = time.monotonic()
print(f"Inicio UTC: {time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())}")
proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)

# Esperar socket del monitor (si KVM falla, QEMU termina inmediatamente)
mon_ready = False
for _ in range(50):
    if proc.poll() is not None:
        break
    if os.path.exists(mon_sock):
        mon_ready = True
        break
    time.sleep(0.1)

if proc.poll() is not None:
    out, err = proc.communicate()
    print(f"ERROR: QEMU terminó prematuramente (exit={proc.returncode}).")
    if out:
        print(out.strip())
    if err:
        print(err.strip())
    sys.exit(1)

if not mon_ready:
    proc.terminate()
    print("ERROR: no apareció el socket del monitor de QEMU.")
    sys.exit(1)

mon = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
mon.settimeout(5.0)
mon.connect(mon_sock)
_ = recv_until_prompt(mon, wait_sec=2.0)

kvm_out = send_mon(mon, "info kvm")
acc_out = send_mon(mon, "info accelerators")
print("\n--- Monitor QEMU: info kvm ---")
print(kvm_out)
print("\n--- Monitor QEMU: info accelerators ---")
print(acc_out)

kvm_enabled = "kvm support: enabled" in kvm_out.lower()
if "unknown command" in acc_out.lower():
    acc_kvm = kvm_enabled
else:
    acc_kvm = "[kvm]" in acc_out.lower()

# Esperar hasta que aparezca `cirros login:` en la consola serie
login_seen = False
boot_elapsed = None
while (time.monotonic() - t0) < timeout_sec:
    if proc.poll() is not None:
        break
    if os.path.exists(serial_log):
        with open(serial_log, encoding="utf-8", errors="replace") as fh:
            content = fh.read()
        if "login:" in content.lower():
            login_seen = True
            boot_elapsed = time.monotonic() - t0
            break
    time.sleep(0.5)

if login_seen:
    print(f"\nPrompt de login detectado en {boot_elapsed:.2f} segundos.")
else:
    print(f"\nAVISO: no se detectó 'login:' antes de {timeout_sec} s.")

if os.path.exists(serial_log):
    with open(serial_log, encoding="utf-8", errors="replace") as fh:
        lines = fh.read().splitlines()
    print("\n--- Últimas líneas de la consola serie de CirrOS ---")
    for ln in lines[-15:]:
        print(ln)

# Cierre limpio ACPI (`system_powerdown`) con respaldo `quit`
try:
    send_mon(mon, "system_powerdown")
except Exception:
    pass

try:
    proc.wait(timeout=15)
    print("\nCierre limpio completado (system_powerdown).")
except subprocess.TimeoutExpired:
    try:
        send_mon(mon, "quit")
    except Exception:
        pass
    try:
        proc.wait(timeout=5)
        print("\nQEMU detenido mediante comando 'quit' del monitor.")
    except subprocess.TimeoutExpired:
        proc.kill()
        proc.wait()
        print("\nQEMU finalizado forzosamente tras agotar tiempo de espera.")
finally:
    try:
        mon.close()
    except Exception:
        pass

if not (kvm_enabled and acc_kvm and login_seen):
    sys.exit(1)
PYEOF
                sub_rc=$?
                printf '[exit=%d]\n' "${sub_rc}"
                exit "${sub_rc}"
            } 2>&1 | tee -a "${TMP_OUT}"
            qemu_rc="${PIPESTATUS[0]}"
            set -e

            if [[ "${qemu_rc}" -ne 0 ]]; then
                OVERALL_OK="false"
            fi
        fi
    fi
else
    printf '\n=== Parte 2 · Prueba QEMU -accel kvm ===\nOmitida por --skip-qemu.\n' | tee -a "${TMP_OUT}"
fi

# ─────────────────────────────────────────────────────────────
# 4. GENERACION DEL INFORME MARKDOWN (local-*)
# ─────────────────────────────────────────────────────────────

if [[ "${WRITE_REPORT}" == "true" ]]; then
    if [[ ! -d "${OUTPUT_DIR}" ]]; then
        printf 'ERROR: el directorio de salida no existe: %s\n' "${OUTPUT_DIR}" >&2
        exit 1
    fi

    date_iso="$(date '+%Y-%m-%d')"
    ts_iso="$(date '+%Y-%m-%d_%H-%M-%S')"
    safe_node="$(printf '%s' "${NODE_NAME}" | tr -cs 'a-zA-Z0-9_-' '-')"
    safe_node="${safe_node#-}"
    safe_node="${safe_node%-}"
    safe_node="${safe_node:-lab-aio}"
    report_file="${OUTPUT_DIR}/local-${ts_iso}_m2-1-01_kvm-anidado_${safe_node}.md"

    if [[ -e "${report_file}" ]]; then
        printf 'ERROR: el archivo de informe ya existe y no se sobrescribirá: %s\n' "${report_file}" >&2
        exit 1
    fi

    os_desc="Linux"
    if [[ -r /etc/os-release ]]; then
        os_desc="$(awk -F= '/^PRETTY_NAME=/{gsub(/^"|"$/, "", $2); print $2}' /etc/os-release)"
    fi

    scope_desc="Parte 1 (kernel KVM) y Parte 2 (arranque QEMU -accel kvm)"
    if [[ "${SKIP_QEMU}" == "true" ]]; then
        scope_desc="Solo Parte 1 (kernel KVM; --skip-qemu)"
    fi

    (
        set -o noclobber
        {
            printf '# Evidencia: Lab M2-1-01 · Verificación obligatoria de KVM anidado\n\n'
            printf '| Campo | Valor |\n'
            printf '|---|---|\n'
            printf '| **Fecha** | %s |\n' "${date_iso}"
            printf '| **Nodo / Entorno** | `%s` (Perfil A) · host de laboratorio (%s) |\n' "${NODE_NAME}" "${CPU_VENDOR}"
            printf '| **Módulo / Laboratorio** | Lab M2-1-01 · %s |\n' "${scope_desc}"
            printf '| **Tipo de captura** | En ejecución (`scripts/setup/02-verificar-kvm.sh`) |\n'
            printf '| **Usuario / Privilegios** | [valor enmascarado por el script] · `sudo` (`root`) |\n'
            printf '| **Comando(s)** | `sudo ./02-verificar-kvm.sh --node %s` |\n' "${NODE_NAME}"
            printf '| **Versión relevante** | %s · OpenStack 2026.1 Gazpacho |\n\n' "${os_desc}"
            printf '## Salida real (sin editar)\n\n'
            printf '```text\n'
            cat "${TMP_OUT}"
            printf '```\n\n'
            printf '## Interpretación\n\n'
            printf 'Pendiente de completar por el autor.\n'
        } > "${report_file}"
    )

    # Si se invocó con sudo, devolver la propiedad del informe al usuario invocador
    # para facilitar la descarga por SFTP/SCP sin requerir permisos de root.
    if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
        chown "${SUDO_USER}:${SUDO_USER}" "${report_file}" 2>/dev/null || true
    fi

    printf '\nInforme local generado (excluido por .gitignore): %s\n' "${report_file}"
    printf 'Revisa privacidad y completa la sección Interpretación antes de retirar el prefijo local-.\n'
fi

if [[ "${OVERALL_OK}" != "true" ]]; then
    printf '\nATENCIÓN: una o más comprobaciones de KVM fallaron. Revisa la salida antes de desplegar OpenStack.\n' >&2
    exit 1
fi

printf '\nVerificación de KVM completada correctamente.\n'
