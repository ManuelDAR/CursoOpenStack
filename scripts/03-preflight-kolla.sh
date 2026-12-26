#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# Script:     03-preflight-kolla.sh
# Módulo:     M2-2 · Paso 7.5 (Preflight dbus y Docker · Fase E2a)
# Impacto:    [READ-ONLY] Solo lectura del sistema; genera informe opcional
#             con prefijo local- (excluido por .gitignore) y nunca sobrescribe
# Uso:        ./scripts/03-preflight-kolla.sh --phase pre
#             sudo ./scripts/03-preflight-kolla.sh --phase post
#             ./scripts/03-preflight-kolla.sh --phase pre --no-report
# Requisito:  VM Linux (Ubuntu 22.04 LTS o Ubuntu 24.04 LTS); en --phase post
#             se recomienda sudo si el usuario no pertenece al grupo docker
# Estado:     🟦 PROPUESTO — no ejecutado
# Ejecuta en: VM Linux del laboratorio (p. ej. lab-aio)
# ─────────────────────────────────────────────────────────────

set -euo pipefail

PHASE="pre"
NODE_NAME="lab-aio"
OUTPUT_DIR=""
WRITE_REPORT="true"

usage() {
    cat <<'EOF'
Uso: 03-preflight-kolla.sh [opciones]

Comprobaciones de solo lectura de dbus y Docker antes (--phase pre) o después
(--phase post) de ejecutar `kolla-ansible bootstrap-servers`.

Opciones:
  --phase <pre|post>   Fase del preflight (por defecto: pre)
  --node <nombre>      Nombre lógico del nodo para el informe (por defecto: lab-aio)
  --output-dir <ruta>  Directorio donde guardar el informe local-*
                       (por defecto: <repo>/evidencias/m2 si existe, o directorio actual)
  --no-report          Mostrar salida solo por terminal sin generar archivo local-*
  -h, --help           Mostrar esta ayuda

Notas de seguridad:
  - El informe se guarda siempre con prefijo local- (excluido por .gitignore),
    con fecha ISO y hora, y el script falla si el archivo ya existe.
  - No modifica el sistema ni lanza contenedores; la prueba de contenedor mínimo
    (`sudo docker run --rm --network none hello-world`) se ejecuta aparte según M2-2 Paso 7.5.
  - No interpreta resultados: deja la sección de interpretación pendiente para el autor.
EOF
}

while [[ "$#" -gt 0 ]]; do
    case "$1" in
        --phase)
            if [[ "$#" -lt 2 ]]; then
                printf 'ERROR: --phase requiere un argumento (pre o post).\n' >&2
                exit 2
            fi
            PHASE="$2"
            shift 2
            ;;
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

if [[ "${PHASE}" != "pre" && "${PHASE}" != "post" ]]; then
    printf 'ERROR: --phase debe ser "pre" o "post" (recibido: %s).\n' "${PHASE}" >&2
    exit 2
fi

# Resolver directorio de salida por defecto sin rutas fijas del autor
if [[ -z "${OUTPUT_DIR}" ]]; then
    script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
    repo_root="$(cd -- "${script_dir}/.." && pwd)"
    if [[ -d "${repo_root}/evidencias/m2" ]]; then
        OUTPUT_DIR="${repo_root}/evidencias/m2"
    else
        OUTPUT_DIR="${PWD}"
    fi
fi

# Archivo temporal para capturar la salida sin editar
TMP_OUT="$(mktemp)"
trap 'rm -f -- "${TMP_OUT}"' EXIT

run_ro() {
    local label="$1"
    shift
    local rc=0
    {
        printf '\n=== %s ===\n' "${label}"
        printf '$ %s\n' "$*"
        "$@" 2>&1 || rc=$?
        printf '[exit=%d]\n' "${rc}"
    } | tee -a "${TMP_OUT}"
    return 0
}

run_shell_ro() {
    local label="$1"
    local cmd_str="$2"
    local rc=0
    {
        printf '\n=== %s ===\n' "${label}"
        printf '$ %s\n' "${cmd_str}"
        bash -o pipefail -c "${cmd_str}" 2>&1 || rc=$?
        printf '[exit=%d]\n' "${rc}"
    } | tee -a "${TMP_OUT}"
    return 0
}

check_dbus() {
    # shellcheck disable=SC2016
    run_ro "Paquetes dbus instalados" \
        dpkg-query -W -f='${Package}\t${Version}\t${Status}\n' dbus dbus-daemon dbus-user-session
    run_ro "Estado systemd de dbus (is-enabled)" systemctl is-enabled dbus
    run_ro "Estado systemd de dbus (is-active)" systemctl is-active dbus
    run_ro "Resumen de servicio dbus" systemctl status dbus --no-pager --lines=5
    if command -v busctl >/dev/null 2>&1; then
        run_shell_ro "Conectividad del bus del sistema (busctl)" \
            "busctl --system list --no-pager | sed -n '1,15p'"
    else
        printf '\n=== busctl ===\nAVISO: busctl no está instalado.\n' | tee -a "${TMP_OUT}"
    fi
}

check_pre_docker_conflicts() {
    # shellcheck disable=SC2016
    run_ro "Paquetes Docker / containerd / Podman presentes en APT" \
        dpkg-query -W -f='${Package}\t${Version}\t${Status}\n' \
        docker.io docker-doc docker-compose docker-compose-v2 podman-docker \
        containerd runc docker-ce docker-ce-cli containerd.io podman

    if command -v snap >/dev/null 2>&1; then
        run_shell_ro "Paquetes Snap relacionados con contenedores" \
            "snap list 2>&1 | grep -Ei 'Name|docker|podman|lxd' || true"
    else
        printf '\n=== Snap ===\nsnap no está instalado en el sistema.\n' | tee -a "${TMP_OUT}"
    fi

    run_ro "Fuentes APT actuales (/etc/apt/sources.list.d)" ls -la /etc/apt/sources.list.d/

    if [[ -d /etc/docker ]]; then
        run_ro "Contenido de /etc/docker" ls -la /etc/docker/
    else
        printf '\n=== /etc/docker ===\nEl directorio /etc/docker no existe todavía (esperado antes de bootstrap-servers).\n' | tee -a "${TMP_OUT}"
    fi

    if command -v docker >/dev/null 2>&1; then
        run_ro "Binario docker detectado antes de bootstrap-servers" docker --version
    else
        printf '\n=== Binario docker ===\ndocker no está instalado todavía (esperado antes de bootstrap-servers).\n' | tee -a "${TMP_OUT}"
    fi
}

check_post_docker() {
    if command -v docker >/dev/null 2>&1; then
        run_ro "Versión de Docker instalada" docker --version
    else
        printf '\n=== Versión de Docker ===\nERROR: el binario docker no está instalado.\n' | tee -a "${TMP_OUT}"
    fi

    run_ro "Servicio docker (is-enabled)" systemctl is-enabled docker
    run_ro "Servicio docker (is-active)" systemctl is-active docker
    run_ro "Resumen de servicio docker" systemctl status docker --no-pager --lines=8

    if [[ -f /etc/apt/sources.list.d/docker.sources ]]; then
        run_ro "Repositorio APT de Docker configurado por bootstrap-servers" \
            cat /etc/apt/sources.list.d/docker.sources
    fi

    if [[ -f /etc/docker/daemon.json ]]; then
        # Enmascara claves potencialmente sensibles si alguien hubiera añadido proxies/credenciales
        run_ro "Configuración /etc/docker/daemon.json (enmascarando secretos si existieran)" \
            sed -E 's/("(password|token|auth|secret|http-proxy|https-proxy)"[[:space:]]*:[[:space:]]*)"[^"]*"/\1"[valor enmascarado por el script]"/gi' \
            /etc/docker/daemon.json
    fi

    if command -v docker >/dev/null 2>&1; then
        run_ro "Resumen clave de docker info (versión, cgroup driver, storage driver)" \
            docker info --format 'ServerVersion={{.ServerVersion}} | CgroupDriver={{.CgroupDriver}} | CgroupVersion={{.CgroupVersion}} | StorageDriver={{.Driver}} | DockerRootDir={{.DockerRootDir}} | OSType={{.OSType}} | Arch={{.Architecture}}'
    fi

    printf '\n=== Recordatorio (fuera del alcance solo lectura de este script) ===\n' | tee -a "${TMP_OUT}"
    printf 'Ejecuta aparte la prueba de contenedor mínimo (M2-2 Paso 7.5):\n' | tee -a "${TMP_OUT}"
    printf '  sudo docker run --rm --network none hello-world\n' | tee -a "${TMP_OUT}"
}

printf 'Preflight Kolla-Ansible (fase: %s · nodo: %s · modo: SOLO LECTURA)\n' "${PHASE}" "${NODE_NAME}" | tee "${TMP_OUT}"

check_dbus
if [[ "${PHASE}" == "pre" ]]; then
    check_pre_docker_conflicts
else
    check_post_docker
fi

if [[ "${WRITE_REPORT}" == "true" ]]; then
    if [[ ! -d "${OUTPUT_DIR}" ]]; then
        printf 'ERROR: el directorio de salida no existe: %s\n' "${OUTPUT_DIR}" >&2
        exit 1
    fi

    date_iso="$(date '+%Y-%m-%d')"
    ts_iso="$(date '+%Y-%m-%d_%H-%M-%S')"
    report_file="${OUTPUT_DIR}/local-${ts_iso}_m2-2-paso7-5_preflight-dbus-docker-${PHASE}_${NODE_NAME}.md"

    # Nunca sobrescribir un informe existente
    if [[ -e "${report_file}" ]]; then
        printf 'ERROR: el archivo de informe ya existe y no se sobrescribirá: %s\n' "${report_file}" >&2
        exit 1
    fi

    # Obtener versión de SO sin exponer modelo de hardware ni usuario personal
    os_desc="Linux"
    if [[ -r /etc/os-release ]]; then
        os_desc="$(awk -F= '/^PRETTY_NAME=/{gsub(/^"|"$/, "", $2); print $2}' /etc/os-release)"
    fi

    (
        set -o noclobber
        {
            printf '# Evidencia: M2-2 Paso 7.5 · Preflight `dbus` y `docker` (fase `%s`)\n\n' "${PHASE}"
            printf '| Campo | Valor |\n'
            printf '|---|---|\n'
            printf '| **Fecha** | %s |\n' "${date_iso}"
            printf '| **Nodo / Entorno** | `%s` (Perfil A) · host de laboratorio (Intel/AMD — indicar al revisar) |\n' "${NODE_NAME}"
            printf '| **Módulo / Laboratorio** | M2-2 · Paso 7.5 (fase `%s`) |\n' "${PHASE}"
            printf '| **Tipo de captura** | En ejecución (`scripts/03-preflight-kolla.sh --phase %s`, solo lectura) |\n' "${PHASE}"
            printf '| **Usuario / Privilegios** | [valor enmascarado por el script — indicar estándar o sudo al revisar] |\n'
            printf '| **Comando(s)** | `./scripts/03-preflight-kolla.sh --phase %s --node %s` |\n' "${PHASE}" "${NODE_NAME}"
            printf '| **Versión relevante** | %s · OpenStack 2024.1 Caracal |\n\n' "${os_desc}"
            printf '## Salida real (sin editar)\n\n'
            printf '```text\n'
            cat "${TMP_OUT}"
            printf '```\n\n'
            printf '## Interpretación y comprobación\n\n'
            printf 'Pendiente de completar por el autor.\n'
        } > "${report_file}"
    )

    printf '\nInforme local generado (excluido por .gitignore): %s\n' "${report_file}"
    printf 'Revisa privacidad y completa la interpretación antes de renombrarlo sin el prefijo local-.\n'
fi
