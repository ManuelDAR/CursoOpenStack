# M4 · Identity Management — Keystone

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E4.
> **Peso en el examen: 15 %.** Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Explicar el modelo de identidad de Keystone: dominios, proyectos, usuarios, grupos y roles.
2. Crear y gestionar dominios, proyectos, usuarios y roles mediante CLI y Horizon.
3. Contrastar los **roles por defecto** (`admin`, `member`, `reader`) y explicar en qué se
   diferencian, incluyendo el rol `reader` (solo lectura) además de `member` vs `admin`.
4. Explicar el modelo de **RBAC con alcance (scope)**: asignación de roles a proyectos,
   dominios y sistemas, y la directiva `enforce_new_defaults` que activa el nuevo modelo.
5. Crear roles personalizados adaptados a un entorno concreto.
6. Asignar y revocar roles sobre proyectos y dominios.
7. Comprender y modificar archivos de política (`policy.yaml`) y reglas de acceso de usuario.
8. Crear y gestionar archivos RC para autenticarse con Keystone desde la CLI.

## Conocimientos necesarios

- [M3 · OpenStack APIs, Horizon y CLI](m3-apis-horizon-cli.md)
- [M1 · Visión general de OpenStack](../01-fundamentos/m1-vision-general-de-openstack.md) § A.3

## Contenidos del temario de referencia (C-DAC)

> «Manage and create domains, projects, users, and roles, understand the differences between the
> member and admin roles, create roles for the environment, create and manage policy files and user
> access rules, create and manage RC files to authenticate with Keystone for command line use.»

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Modelo de identidad; dominios como fronteras de aislamiento; proyectos como contenedores de recursos; roles y su ámbito; federación; tokens vs. credenciales |
| **B · Administración práctica** | Creación de dominios/proyectos/usuarios/roles por CLI y Horizon; asignación de roles; archivos de política; RC files; `clouds.yaml` |
| **C · Laboratorios** | Lab M4-01 · Jerarquía multi-proyecto · Lab M4-02 · Usuario con rol mínimo · Lab M4-03 · Rol personalizado · Lab M4-04 · Política de acceso |
| **D · Evaluación** | Preguntas teóricas, ejercicios, escenario: «otorga acceso limitado a un proyecto sin dar admin» |

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa en el examen |
|---|---|
| **Dominio** | Frontera de aislamiento; los usuarios de un dominio no ven los proyectos de otro |
| **Proyecto** | Contenedor de recursos y de cuotas; base de la segmentación multi-tenant |
| **Rol** | Conjunto de permisos; su ámbito determina si aplica a un proyecto, a un dominio o al sistema |
| **Roles por defecto** | `admin`, `member` y `reader`; `member` vs `admin` es pregunta explícita del temario, y `reader` (solo lectura) completa el modelo |
| **RBAC con alcance (*scope*)** | Modelo moderno de autorización: asignaciones con alcance de proyecto, dominio o sistema; en **2026.1 Gazpacho**, Keystone, Nova, Neutron y Glance aplican `enforce_new_defaults=True` y `enforce_scope=True` por defecto, mientras que Cinder todavía los sobrescribe a `False` (consulta [Requisitos y versiones](../00-requisitos-y-versiones.md#38-keystone-y-políticas-rbac-en-20261-gazpacho)) |
| **policy.yaml** | Reglas de acceso a nivel de API; su modificación tiene efecto inmediato |
| **Archivo RC / `clouds.yaml`** | Automatizan la autenticación; su mal uso es la causa más frecuente de error en la CLI |

> **Ampliaciones recomendadas (evidencia complementaria):** al contrastar el temario Mirantis OS220
> se detectaron cuatro temas sin cubrir aún en este plan: autenticación multifactor (**MFA/TOTP**),
> **roles implícitos**, opciones de seguridad de contraseñas y **límites unificados**. Consulta el
> detalle en [Mirantis frente al examen COA](../referencias/mirantis-vs-coa.md).

## Referencia de diseño

Ver [Arquitectura del laboratorio](../02-laboratorio/arquitectura-del-lab.md) para el contexto del
entorno.
