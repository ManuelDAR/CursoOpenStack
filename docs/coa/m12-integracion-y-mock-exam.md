# M12 · Integración y examen simulado

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E7, tras completar todos los
> módulos. Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes ser capaz de:

1. Resolver escenarios que combinan **varios servicios** a la vez (identidad + red + compute +
   almacenamiento + imagen).
2. Trabajar **sin instrucciones detalladas**, como en una evaluación real.
3. Administrar un entorno completo dentro de un timebox de 3 horas.
4. Diagnosticar problemas que atraviesan la cadena completa de servicios.
5. Documentar el propio trabajo con el rigor de una evidencia técnica.

## Conocimientos necesarios

**Todos los módulos anteriores:**

- [M3 · APIs, Horizon y CLI](m3-apis-horizon-cli.md)
- [M4 · Identity (Keystone)](m4-identity-keystone.md)
- [M5 · Compute I](m5-compute-nova-i.md) y [M6 · Compute II](m6-compute-nova-ii.md)
- [M7 · Networking I](m7-networking-neutron-i.md) y [M8 · Networking II](m8-networking-neutron-ii.md)
- [M9 · Block Storage (Cinder)](m9-block-storage-cinder.md)
- [M10 · Object Storage (Swift)](m10-object-storage-swift.md)
- [M11 · Image Management (Glance)](m11-image-management-glance.md)

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Escenarios de integración** | Ejercicios que cruzan tres o más servicios |
| **B · Mock exam 1** | Tras completar M4–M8 |
| **C · Mock exam 2** | Tras completar todos los módulos; estilo examen completo, 3 h cronometradas |
| **D · Autoevaluación** | Baremo y análisis de fallos |

## Escenarios de integración previstos

### Escenario 1 · Despliegue completo de un entorno de proyecto

> Un equipo necesita un entorno aislado con: un proyecto propio, un usuario con rol limitado, una
> red selfservice con router, una imagen personalizada, dos instancias (una pública por floating IP
> y otra privada), un volumen persistente en una de ellas, y reglas de acceso que impidan que la
> instancia privada sea alcanzable desde el exterior.
>
> **Sin instrucciones.** Identifica recursos, secuencia y comandos.

### Escenario 2 · Recuperación tras un fallo

> Una instancia está en estado `ERROR`, un volumen no aparece en el sistema invitado y un
> security group bloquea el tráfico. Documenta el diagnóstico y la recuperación, explicando en cada
> paso qué comando usaste y por qué.

### Escenario 3 · Migración entre proyectos

> Un proyecto debe migrar sus recursos (imagen, volúmenes, instancias) a otro proyecto,
> manteniendo la accesibilidad. Identifica las limitaciones de cada recurso y el procedimiento.

## Formato del examen simulado

| Aspecto | Valor |
|---|---|
| Duración | 3 horas, cronometradas |
| Instrucciones | Solo el objetivo, sin procedimiento |
| Herramientas | CLI de OpenStack y Horizon |
| Entorno | El cloud multi-nodo del laboratorio |
| Criterios | Ver `exams/mock-exam-*/criterios.md` |

## Diferencia con el examen oficial

| Aspecto | Examen oficial COA | Mock exam de este repo |
|---|---|---|
| Proctorizado | Sí, con webcam y micrófono | No |
| Idioma | Inglés | Español en la práctica |
| Versión evaluada | La release vigente | La del laboratorio |
| Repetición | No permite | Sí |
| Coste | 400 USD | — |

> **Advertencia.** Los mock exams de este repositorio **no son el examen oficial** y no reproducen
> su contenido. Su finalidad es verificar la competencia práctica en un entorno real y construir el
> hábito de trabajar bajo timebox sin instrucciones detalladas.

## Criterios de cierre del nivel COA

Este módulo consolida las competencias prácticas de todo el nivel COA antes de avanzar hacia el
nivel intermedio ([OpenStack Integrator](../integrador/README.md)):

1. Completa y documenta con evidencias ambos exámenes simulados dentro del límite de 3 horas.
2. Verifica que todos los dominios de la [matriz de cobertura](../00-cobertura-examen.md) (Compute,
   Networking, Identity, Block Storage, Image Management y cobertura de Object Storage) cuentan con
   evidencias archivadas en `evidencias/2026.1/`.
3. Si OpenInfra publicara confirmación textual sobre la versión evaluada del COA, registra las
   diferencias reales observadas frente al laboratorio **2026.1 Gazpacho** en
   [Requisitos y versiones](../00-requisitos-y-versiones.md#4-relación-entre-la-versión-del-laboratorio-20261-y-el-examen-coa).
