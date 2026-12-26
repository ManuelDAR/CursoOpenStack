# M3 · OpenStack APIs, Horizon y CLI

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E4, tras el despliegue del
> laboratorio. Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Explicar qué es una API REST y cómo se estructura una petición HTTP hacia OpenStack.
2. Identificar los endpoints del catálogo de servicios y su relación con Keystone.
3. Obtener y reutilizar un token de autenticación.
4. Instalar y configurar el cliente `openstack` (python-openstackclient).
5. Trabajar con archivos RC y con `clouds.yaml`.
6. Realizar las mismas operaciones por CLI y por Horizon, y comparar ambas experiencias.
7. Interpretar la salida formateada de la CLI y usar opciones como `--format`, `--column` y `--max-width`.

## Conocimientos necesarios

- [M1 · Visión general de OpenStack](../01-fundamentos/m1-vision-general-de-openstack.md)
- Conceptos de API REST: métodos HTTP, códigos de estado, JSON.

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | API REST en OpenStack; Identity API v3; catálogo de servicios; tokens; Horizon como consumidor de las mismas APIs |
| **B · Administración práctica** | Instalación del cliente; configuración del RC; `clouds.yaml`; exploración con `curl`; primeras operaciones en Horizon |
| **C · Laboratorios** | Lab M3-01 · Exploración del catálogo · Lab M3-02 · Autenticación manual con curl · Lab M3-03 · CLI vs Horizon |
| **D · Evaluación** | Preguntas teóricas, ejercicios, escenario de troubleshooting de autenticación |

## Por qué este módulo es formativo y no evaluable

El examen COA **no evalúa la instalación ni el uso de APIs como dominio propio**: presupone que el
candidato ya maneja CLI y Horizon. Sin embargo, comprender la capa de API es lo que permite
diagnosticar fallos que la CLI no explica, y es la base de todo lo que viene después.

## Referencia de diseño

Ver [Arquitectura del laboratorio](../02-laboratorio/arquitectura-del-lab.md) para el contexto del
entorno.