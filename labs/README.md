# Laboratorios

Directorio de los laboratorios del proyecto. Un subdirectorio por módulo, y dentro de cada uno,
un subdirectorio por laboratorio.

---

## Estructura

```text
labs/
├── m0-fundamentos/
│   └── lab-01-diagnostico-virtualizacion/
│       ├── README.md          ← objetivo, prerrequisitos, procedimiento,
│       │                        resultado esperado, comprobaciones,
│       │                        problemas frecuentes, soluciones
│       ├── scripts/           ← scripts comentados
│       └── verify/            ← comprobaciones
├── m1-openstack/
├── m2-entorno/
│   ├── README.md
│   ├── m2-1-01-verificacion-kvm-anidado/   ← lab puerta bloqueante de E2a
│   └── m2-2-01-aio-completo/               ← lab de validación completa E2a (Perfil A)
├── m4-keystone/
├── m5-compute-i/
├── m6-compute-ii/
├── m7-networking-i/
├── m8-networking-ii/
├── m9-cinder/
├── m10-swift/
└── m11-glance/
```

## Plantilla de laboratorio

Cada `README.md` de laboratorio sigue esta estructura:

| Sección | Contenido |
|---|---|
| **Objetivo** | Qué se logra al completarlo |
| **Conocimientos necesarios** | Teoría previa requerida (enlazar al módulo) |
| **Requisitos** | Estado previo del entorno y acceso necesario |
| **Arquitectura** | Diagrama o descripción de los componentes implicados |
| **Procedimiento** | Pasos numerados |
| **Comandos** | Cada comando con su nodo, usuario y contexto |
| **Resultado esperado** | Qué debe observarse |
| **Comprobaciones** | Cómo verificar que funcionó |
| **Problemas frecuentes** | Síntomas, causas y soluciones |

> **Comprobaciones ejecutables:** cada lab termina con comandos de verificación y **salida
> esperada en forma de patrón** (no de salida inventada). La salida real se archiva en
> `evidencias/` con la plantilla del repo; mientras no exista, el lab queda 🟦 Propuesto.

## Progresión de dificultad

Los laboratorios aumentan progresivamente:

1. **Guiados** — instrucciones paso a paso (M4–M7).
2. **Semiguías** — se da el objetivo, no el procedimiento (M8).
3. **Abiertos** — escenarios sin instrucciones, como en una evaluación real (M9–M12).

## Reglas

- 🟦 Los laboratorios marcados como **propuestos** no se han ejecutado; sus salidas son ilustrativas.
- 🟩 Los laboratorios **verificados** incluyen la salida real, la fecha y el nodo de ejecución.
- **Nunca** se incluyen credenciales, tokens ni claves privadas. Los ejemplos usan placeholders
  y archivos `*.example`.
- Ninguna operación destructiva (particionado, formateo, borrado) se ejecuta sin autorización
  explícita.

## Estado actual

| Módulo | Laboratorio | Estado |
|---|---|---|
| M0 | Lab 01 · Diagnóstico de capacidad de virtualización | 🟦 Propuesto (documentado en el módulo) |
| M1 | Lab 01 · Cartografía de una nube OpenStack | 🟦 Propuesto (documentado en el módulo) |
| M2-1 | Lab M2-1-01 · Verificación de KVM anidado | 🟦 Propuesto (`labs/m2-entorno/`) |
| M2-2 | Lab M2-2-01 · Despliegue y validación completa AIO (Perfil A) | 🟦 Propuesto (`labs/m2-entorno/`) |
| M2-3–M11 | — | ⏳ Pendientes de desarrollo |
