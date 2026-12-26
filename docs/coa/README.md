# Módulos de administración COA

Directorio de los módulos que cubren los dominios evaluados en la certificación Certified
OpenStack Administrator.

---

## Estado de desarrollo

| Módulo | Dominio | Peso en el examen | Estado |
|---|---|---|---|
| [M3](m3-apis-horizon-cli.md) · APIs, Horizon y CLI | Formativo | — | ⏳ Pendiente |
| [M4](m4-identity-keystone.md) · Identity (Keystone) | Identity | 15 % | ⏳ Pendiente |
| [M5](m5-compute-nova-i.md) · Compute I (Nova) | Compute | 35 % (M5+M6) | ⏳ Pendiente |
| [M6](m6-compute-nova-ii.md) · Compute II (Nova) | Compute | 35 % (M5+M6) | ⏳ Pendiente |
| [M7](m7-networking-neutron-i.md) · Networking I (Neutron) | Networking | 30 % (M7+M8) | ⏳ Pendiente |
| [M8](m8-networking-neutron-ii.md) · Networking II (Neutron) | Networking | 30 % (M7+M8) | ⏳ Pendiente |
| [M9](m9-block-storage-cinder.md) · Block Storage (Cinder) | Block Storage | 10 % | ⏳ Pendiente |
| [M10](m10-object-storage-swift.md) · Object Storage (Swift) | Object Storage | 5 % | ⏳ Pendiente |
| [M11](m11-image-management-glance.md) · Image Management (Glance) | Image Management | 5 % | ⏳ Pendiente |
| [M12](m12-integracion-y-mock-exam.md) · Integración y mock exam | — | — | ⏳ Pendiente |

**Fundamento previo obligatorio:** [M0](../01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md)
y [M1](../01-fundamentos/m1-vision-general-de-openstack.md).

---

## Estructura de cada módulo

Cada módulo sigue la metodología acordada, con cuatro partes:

| Parte | Contenido |
|---|---|
| **A · Fundamentos teóricos** | Definiciones, arquitectura, componentes, funcionamiento interno, relaciones con otros servicios, casos de uso |
| **B · Administración práctica** | Instalación, configuración, administración por CLI y por Horizon, verificación, resolución de problemas |
| **C · Laboratorios** | Objetivo, conocimientos necesarios, requisitos, arquitectura, procedimiento, comandos, resultado esperado, comprobaciones, problemas frecuentes, soluciones |
| **D · Evaluación** | Preguntas teóricas, ejercicios de administración, escenarios prácticos, resolución de incidencias |

## Orden de desarrollo previsto

1. **M3** — APIs, Horizon y CLI (prerrequisito de todo lo demás)
2. **M4** — Identity (Keystone): sin identidad no hay acceso a ningún servicio
3. **M5, M6** — Compute (35 % del examen)
4. **M7, M8** — Networking (30 % del examen)
5. **M9, M10, M11** — Almacenamiento e imágenes
6. **M12** — Integración y examen simulado

## Peso relativo en el estudio

Compute y Networking suman el **65 %** de la evaluación. La inversión de tiempo y el número de
laboratorios se distribuyen en consecuencia.

| Dominio | Peso | Módulos |
|---|---|---|
| Compute | 35 % | M5, M6 |
| Networking | 30 % | M7, M8 |
| Identity | 15 % | M4 |
| Block Storage | 10 % | M9 |
| Object Storage | 5 % | M10 |
| Image Management | 5 % | M11 |

> ℹ️ Los pesos provienen de la documentación oficial consultada en la fecha registrada en
> [Requisitos y versiones](../00-requisitos-y-versiones.md#4-evidencia-sobre-la-versión-evaluada-en-el-examen-coa).