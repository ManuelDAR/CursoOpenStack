# Evidencias

Registro de las ejecuciones reales del laboratorio. Cada evidencia documenta **qué se ejecutó,
dónde, cuándo y con qué resultado**.

---

## Propósito

Las evidencias son la base de la clasificación de los documentos del proyecto
(🟦 Propuesto / 🟨 Ejecutado / 🟩 Verificado). Sin evidencia, un procedimiento no puede afirmarse
verificado.

## Convención de directorios y nombres

```text
evidencias/
├── 2026.1/                                ← evidencias activas de OpenStack 2026.1 Gazpacho
│   ├── README.md                          ← índice y lista de comprobación E2a (2026.1)
│   └── 2026-MM-DD_<paso-o-lab>_<qué-comprueba>_<nodo>.md
├── historico/
│   └── caracal-2024.1/                    ← archivo histórico cerrado (solo consulta)
│       └── README.md
└── 2026-12-22_*.png                       ← capturas documentales de E0/E1
```

Formato de archivo: `<AAAA-MM-DD>_<paso-o-laboratorio>_<qué-comprueba>_<nodo>.<extensión>`

> **Regla de separación histórico/activo:** todas las ejecuciones nuevas del curso sobre **OpenStack
> 2026.1 Gazpacho** van en [`evidencias/2026.1/`](2026.1/README.md). No mezcles evidencias del
> intento archivado de Caracal 2024.1 ([`evidencias/historico/caracal-2024.1/`](historico/caracal-2024.1/README.md))
> con el despliegue activo.

## Plantilla de evidencia

Cada archivo de evidencia incluye una cabecera:

````markdown
# Evidencia: <título descriptivo>

| Campo | Valor |
|---|---|
| **Fecha** | AAAA-MM-DD |
| **Nodo / Entorno** | `lab-aio` (Perfil A) · host de laboratorio (Intel/AMD) |
| **Módulo / Laboratorio** | M2-2 / Paso 4 |
| **Usuario / Privilegios** | estándar / `sudo` (sin datos personales reales) |
| **Comando(s)** | `<comando ejecutado>` |
| **Versión relevante** | Ubuntu 24.04 LTS · OpenStack 2026.1 Gazpacho |

## Salida real (sin editar)

```text
<salida REAL, sin editar>
```

## Interpretación

<qué demuestra esta salida y por qué>
````

## Reglas

| Regla | Motivo |
|---|---|
| ❌ Nunca incluir contraseñas, tokens ni claves privadas | El repositorio es público |
| ❌ Nunca incluir datos personales reales (nombres, correos, IP públicas, modelo exacto de equipo) | Privacidad y neutralidad de hardware |
| ❌ No editar la salida para «que se vea mejor» | Integridad |
| ✅ Si algo falló, documentar el fallo | Las incidencias son información valiosa |
| ✅ Anotar la fecha ISO y el nodo | Trazabilidad y reproducibilidad |

## Estado

| Conjunto de evidencias | Estado |
|---|---|
| Capturas documentales de E0/E1 (`evidencias/2026-12-22_*.png`) | 📘 Referencia documental (sin ejecución de OpenStack) |
| Evidencias activas 2026.1 ([`evidencias/2026.1/README.md`](2026.1/README.md)) | 🟦 Propuesto (en preparación para OpenStack 2026.1 Gazpacho; sin ejecuciones todavía) |
| Evidencias históricas de Caracal 2024.1 ([`evidencias/historico/caracal-2024.1/README.md`](historico/caracal-2024.1/README.md)) | 📚 Archivo histórico cerrado (ver [CARACAL-2024.1-ESTADO.md](../docs/historico/CARACAL-2024.1-ESTADO.md)) |
| Ejecuciones reales de módulos COA (M3–M12) | ⏳ Pendientes |

> Ningún procedimiento se marca 🟩 Verificado hasta completar todos sus criterios de aceptación con
> evidencias reales archivadas y revisadas.
