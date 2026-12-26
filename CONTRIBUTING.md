# Cómo contribuir a este repositorio

Guía para colaboradores (y para el mantenimiento del propio proyecto).

---

## El archivo `.gitignore`

El archivo [`.gitignore`](.gitignore) de la raíz contiene **solo patrones y comentarios
`#`**, porque Git trata cada línea como un patrón de exclusión. La explicación de cada grupo
de patrones vive en este documento, no en el `.gitignore`:

| Grupo | Qué excluye | Por qué |
|---|---|---|
| `*openrc*` | `openrc`, `admin-openrc.sh`, cualquier archivo con `openrc` en el nombre | Kolla-Ansible genera `admin-openrc.sh` con credenciales; los patrones anteriores (`openrc`, `*-rc`) no lo cubrían |
| `clouds.yaml`, `secure.yaml`, `passwords.yml` | Configuraciones de cliente y de Kolla con contraseñas | Credenciales reales |
| `*.pem`, `*.key`, `id_rsa`, `*.p12`, `secrets/` | Claves privadas | Compromete el acceso a los nodos |
| `*.token`, `*.secrets`, `*.credentials`, `.token`, `*.netrc` | Tokens y archivos de sesión | **Acotados a extensiones concretas** a propósito: los patrones amplios (`*token*`, `*secret*`, `*credential*`) ocultarían documentación legítima (p. ej. un futuro `tokens-keystone.md`) |
| `config/kolla/globals.yml`, `config/kolla/passwords*`, `config/inventory/*` | Configuración local de Kolla-Ansible e inventario real | Permiten trabajo local seguro; el inventario real revela topología |
| `.git-respaldo/` | Copia del directorio `.git` dentro del árbol de trabajo | Contiene `logs/HEAD` con el correo del autor; no debe versionarse |
| `evidencias/**/local-*` | Evidencias con datos sensibles | Se revisan manualmente antes de versionarse |
| `Thumbs.db`, `.vscode/`, `.idea/`, `*~`, `.DS_Store` | Basura del sistema y del editor | — |
| `.venv/`, `venv/`, `__pycache__/`, `*.pyc`, `*.tmp`, `*.log`, `*.bak` | Entornos virtuales y temporales | — |
| `.env`, `.env.*` | Variables de entorno | — |

### Negaciones al final

Las líneas `!*.example`, `!config/inventory/*.example` y `!.env.example` están **al final**
del archivo. Las negaciones de Git solo ganan a los patrones que aparecen *antes* de ellas, y
no es posible re-incluir un archivo cuyo directorio padre está excluido. Por eso:

- `config/inventory/*` (con asterisco) en lugar de `config/inventory/` (solo directorio): si se
  excluye el directorio completo, la negación `!config/inventory/*.example` no funciona.
- `config/kolla/passwords*` también coincide con `passwords.example`; la negación `!*.example` lo
  reincorpora porque está colocada después.

## Procedimiento antes de cada commit

1. Revisar `git status` y verificar que no aparece ningún archivo de la sección «Credenciales».
2. Confirmar que los archivos de configuración reales están excluidos (`git check-ignore -v <archivo>`).
3. Si se va a publicar una evidencia, revisarla manualmente para eliminar datos sensibles.
4. Comprobar que los `*.example` siguen versionados (`git ls-files config/`).

> **Advertencia.** `.gitignore` previene el versionado accidental, pero **no elimina** un secreto
> que ya fue commiteado. Si algún archivo con credenciales llega a versionarse, debe retirarse del
> historial y **rotarse la credencial**, no solo borrarse el archivo.

## Plantilla de PR

Las pull requests usan la plantilla [`PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md),
que incluye la casilla **«he ejecutado y adjuntado evidencia»** para los cambios que tocan
procedimientos del laboratorio.

## Calidad documental

El repositorio incluye comprobaciones de calidad en CI (`.github/workflows/quality.yml`):
`markdownlint` (Markdown), `lychee` (enlaces), `shellcheck` (scripts bash) y corrector
ortográfico. Ver el archivo de flujo para los detalles de configuración.