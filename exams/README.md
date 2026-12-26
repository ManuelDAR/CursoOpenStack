# Exámenes y evaluaciones

Materiales de evaluación del proyecto: exámenes simulados y cuestionarios por módulo.

---

## Estructura prevista

```text
exams/
├── mock-exam-1/
│   ├── README.md              ← instrucciones, reglas, cronometraje
│   ├── escenarios/            ← tareas prácticas cronometradas
│   └── criterios.md           ← baremo de evaluación
├── mock-exam-2/
└── cuestionarios/
    ├── README.md
    ├── m0-m1-cuestionario.md      ← preguntas (sin respuestas)
    ├── m0-m1-solucionario.md      ← respuestas comentadas (separado)
    └── rubrica.md                 ← baremo de corrección
```

## Formato del examen oficial COA

Datos verificados en la [página oficial](https://www.openstack.org/coa/) en la fecha registrada en
[Requisitos y versiones](../docs/00-requisitos-y-versiones.md).

| Aspecto | Detalle |
|---|---|
| Formato | Basado en desempeño (performance-based) |
| Duración | 3 horas |
| Entrega | Online, proctorizado por webcam, micrófono y pantalla |
| Idioma | Inglés únicamente |
| Repetición | No permite repetición |
| Navegador requerido | Chrome o Chromium actualizado |

## Adaptación al laboratorio

Los exámenes simulados de este repositorio **no reproducen el examen oficial** —no es posible ni
deseable—, sino que replican su **espíritu**: tareas prácticas de administración resueltas en un
entorno real, con CLI y Horizon, **sin instrucciones detalladas**.

### Características de los mock exams

| Característica | Descripción |
|---|---|
| Duración | 3 horas, cronometradas |
| Entorno | El cloud multi-nodo del laboratorio |
| Instrucciones | Solo el objetivo; **no** el procedimiento |
| Herramientas | CLI de OpenStack y Horizon |
| Idioma | Español en la práctica; el oficial es en inglés |
| Criterios | Ver `criterios.md` de cada examen |

## Progresión

1. **Cuestionarios por módulo** — al terminar cada módulo (M4–M11).
2. **Escenarios aislados** — semiguías, con objetivo pero sin procedimiento.
3. **Mock exam 1** — tras completar M4–M8 (identidad, compute, networking).
4. **Mock exam 2** — tras completar todos los módulos, estilo examen completo.

## Estado

| Elemento | Estado |
|---|---|
| Mock exam 1 | ⏳ Pendiente de desarrollo (E7) |
| Mock exam 2 | ⏳ Pendiente de desarrollo (E7) |
| Cuestionarios M0–M1 | 🟦 Propuesto (preguntas + solucionario separado + rúbrica en `cuestionarios/`) |
| Cuestionarios M4–M11 | ⏳ Pendientes (al desarrollar cada módulo) |

> **Claves de respuesta:** las preguntas teóricas D.1 de los módulos no tienen respuestas en
> el cuerpo del módulo; el solucionario vive separado en `exams/cuestionarios/` para no
> contaminar el enunciado.
