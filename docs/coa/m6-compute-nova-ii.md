# M6 · Compute II — Nova (snapshots, cuotas y troubleshooting)

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E4.
> **Peso en el examen: 35 % compartido con M5.** Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Crear, listar y gestionar **snapshots** de instancia y comprender su relación con las imágenes.
2. Interpretar y modificar **cuotas** de compute por proyecto.
3. Gestionar metadatos y *personality* (inyección de claves y archivos de usuario) de una instancia.
4. Diagnosticar una instancia en estado `ERROR` o bloqueada.
5. Diferenciar entre snapshot de instancia, imagen de Glance y volumen de Cinder.
6. Trabajar con *host aggregates* y *availability zones* a nivel de operación.

## Conocimientos necesarios

- [M5 · Compute I](m5-compute-nova-i.md)
- [M4 · Identity (Keystone)](m4-identity-keystone.md)

## Contenidos del temario de referencia (C-DAC)

> «…manage Nova host consoles, manage instance snapshots, manage instance quotas.»

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Modelo de snapshot (qcow2, backing file); relación con Glance; modelo de cuotas y su aplicación; *availability zones*; *host aggregates*; límites de recursos |
| **B · Administración práctica** | Creación y restauración de snapshots; gestión de cuotas; metadatos; `openstack server` en todas sus operaciones |
| **C · Laboratorios** | Lab M6-01 · Snapshot y restauración · Lab M6-02 · Gestión de cuotas · Lab M6-03 · Instancia en ERROR · Lab M6-04 · **Escenario abierto sin instrucciones** |
| **D · Evaluación** | Preguntas teóricas, ejercicios, escenarios de troubleshooting |

## Escenario destacado de este módulo

> **Escenario abierto.** «Un usuario necesita una copia de seguridad de su instancia antes de una
> actualización, y quiere poder volver atrás si algo falla. Además, el proyecto ha agotado su
> cuota de instancias y debe poder crear dos más.»
>
> No se da el procedimiento. Debes identificar los recursos implicados, la secuencia de
> operaciones y los comandos necesarios.

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa |
|---|---|
| **Snapshot de instancia** | Copia del estado del disco; se convierte en imagen usable |
| **Cuotas** | Su agotamiento es una causa frecuente de fallo de lanzamiento |
| **Estado ERROR** | Requiere diagnóstico por logs y por estado del servicio compute |
| **Metadatos** | Permiten buscar y agrupar instancias; algunos afectan a la planificación (*scheduling*) |

> **Ampliaciones recomendadas (evidencia complementaria):** al revisar Mirantis OS220 se detectaron
> temas prácticos de cómputo aún no planificados en M5/M6: **grupos de servidores (*server groups*)**,
> **migración en vivo**, **precarga de imágenes** y **estadísticas mediante Placement** (`osc-placement`).
> Consulta [Mirantis frente al examen COA](../referencias/mirantis-vs-coa.md).