# Evidencias

Registro de las ejecuciones reales del laboratorio. Cada evidencia documenta **qué se ejecutó,
dónde, cuándo y con qué resultado**.

---

## Propósito

Las evidencias son la base de la clasificación de los documentos del proyecto
(🟦 Propuesto / 🟨 Ejecutado / 🟩 Verificado). Sin evidencia, un procedimiento no puede afirmarse
verificado.

## Convención de nombres

```text
evidencias/
├── m0/
│   └── 2026-08-XX_lab-01_kvm-ok_nodo1.txt
├── m1/
├── m2/
└── ...
```

Formato: `<fecha>_<laboratorio>_<qué-comprueba>_<nodo>.<extensión>`

## Plantilla de evidencia

Cada archivo de evidencia incluye una cabecera:

````markdown
# Evidencia: <título descriptivo>

| Campo | Valor |
|---|---|
| **Fecha** | AAAA-MM-DD |
| **Nodo** | nodo1 / nodo2 / nodo3 |
| **Módulo / Laboratorio** | M0 / Lab 01 |
| **Usuario** | `<usuario>` (sin datos personales reales si el repo es público) |
| **Comando(s)** | `<comando ejecutado>` |
| **Versión relevante** | `<versión del componente>` |

## Salida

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
| ❌ Nunca incluir datos personales reales (nombres, correos, IP públicas propias) | Privacidad |
| ❌ No editar la salida para «que se vea mejor» | Integridad |
| ✅ Si algo falló, documentar el fallo | Las incidencias son información valiosa |
| ✅ Anotar la fecha y el nodo | Trazabilidad y reproducibilidad |

## Estado

| Evidencia | Estado |
|---|---|
| Capturas documentales de E0/E1 (`evidencias/2026-12-22_*.png`) | 📘 Referencia documental (sin ejecución de OpenStack) |
| Evidencias en curso de E2a ([`evidencias/m2/README.md`](m2/README.md)) | 🟨 Parcialmente ejecutado (M2-1 y M2-2 Pasos 1–7 archivados; faltan prueba QEMU KVM, retroactivas, Paso 7.5 y Pasos 8–10) |
| Ejecuciones reales de laboratorio (M3–M12) | ⏳ Pendientes |

> Ningún procedimiento se marca 🟩 Verificado hasta completar todos sus criterios de aceptación con
> evidencias reales archivadas y revisadas.
