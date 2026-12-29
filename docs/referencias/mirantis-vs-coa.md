# Comparativa: temarios de Mirantis frente al examen COA

> 📘 **Estado:** análisis teórico contrastado con fuentes externas y con la lista oficial de
> requisitos del COA (consultadas el **2026-12-17** y el **2026-12-22**).

> **Advertencia de alcance.** **Mirantis no define el examen COA.** Sus cursos son un recurso de
> formación comercial que aporta **evidencia complementaria** sobre prácticas habituales de
> administración y sobre las implementaciones de referencia (Open vSwitch para capa 2, LVM para
> almacenamiento de bloques y KVM/QEMU como hipervisor). La única especificación vinculante del
> examen es la publicada por la OpenInfra Foundation en
> [openstack.org/coa/requirements](https://www.openstack.org/coa/requirements/).

---

## 1. Cursos consultados (parafraseados)

Fuentes consultadas en [Mirantis Training](https://training.mirantis.com/) el 2026-12-17 y el
2026-12-22 (sin reproducir texto literal):

| Curso | Duración | Versión indicada | Rol respecto al COA |
|---|---|---|---|
| **OS100** (fundamentos de OpenStack) | 1 día | No indica versión | Introducción general a computación en la nube, historia y arquitectura de OpenStack |
| **OS220** (administración y operaciones) | 4 días | **Caracal** (en el título) | Declara preparar las competencias prácticas evaluadas en el COA sobre servicios núcleo y servicios ampliados |
| **OS250** (programa intensivo de administración) | 5 días | **Caracal** (en el título) | Paquete combinado de OS100 (día 1) y OS220 (días 2 a 5) |

---

## 2. Cruce de temas: Mirantis → tareas oficiales COA → repositorio

Leyenda de estado en el repositorio:

- **Planificado:** aparece explícitamente en los objetivos y la estructura prevista del módulo.
- **Parcial:** se menciona en el módulo, pero requiere profundización o práctica dedicada al
  redactar el contenido.
- **Hueco:** el curso lo trata dentro de un dominio oficial del COA y **no está contemplado** en el
  plan actual del repositorio.
- **Fuera de COA → Integrator:** verificado en `openstack.org/coa/requirements/` (2026-12-22) que
  **no** forma parte de los dominios ni de las tareas del examen COA; se mueve a la hoja de ruta de
  [OpenStack Integrator](../integrador/README.md).

### Fundamentos (OS100 / base de OS250)

| Tema del curso (parafraseado) | Tarea oficial del COA | Módulo del repo | Estado de cobertura |
|---|---|---|---|
| Conceptos de nube, IaaS/PaaS/SaaS, virtualización e historia de OpenStack | Base formativa (sin peso propio) | [M0](../01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md) y [M1](../01-fundamentos/m1-vision-general-de-openstack.md) | Planificado (desarrollado en M0/M1) |

### Identidad — Keystone (dominio COA: 15 %)

| Tema del curso (parafraseado) | Tarea oficial del COA | Módulo del repo | Estado de cobertura |
|---|---|---|---|
| Autenticación, emisión y validación de tokens, archivos RC y `clouds.yaml` | Crear y gestionar archivos RC para autenticarse con Keystone | [M3](../coa/m3-apis-horizon-cli.md) y [M4](../coa/m4-identity-keystone.md) | Planificado |
| Catálogo de servicios y endpoints | Uso de CLI/Horizon y Keystone | M3 y M4 | Planificado |
| Modelo RBAC, roles `admin`/`member`/`reader`, roles personalizados y políticas (`policy.yaml`) | Gestionar dominios, proyectos, usuarios y roles; diferenciar `member` y `admin`; crear roles y gestionar políticas | M4 | Planificado |
| **Autenticación multifactor (MFA / TOTP)** | Relacionado con gestión de usuarios y autenticación en Keystone | M4 | **Hueco** |
| **Opciones de seguridad de contraseñas** (caducidad, bloqueo, historial) | Relacionado con gestión de usuarios y reglas de acceso en Keystone | M4 | **Hueco** |
| **Roles implícitos (*implied roles*)** | Relacionado con gestión de roles y RBAC en Keystone | M4 | **Hueco** |
| **Límites unificados (*unified limits*)** | Gestión de límites y cuotas integradas con Keystone | M4 | **Hueco** |

### Gestión de imágenes — Glance (dominio COA: 5 %)

| Tema del curso (parafraseado) | Tarea oficial del COA | Módulo del repo | Estado de cobertura |
|---|---|---|---|
| Creación, subida y ciclo de vida de imágenes (públicas y privadas) | Subir una imagen, gestionar imágenes y distinguir públicas frente a privadas | [M11](../coa/m11-image-management-glance.md) | Planificado |
| Personalización al arranque con `cloud-init` | Gestión de imágenes y lanzamiento con inyección de configuración | M11 y M5 | Planificado (Lab M11-04) |
| **Metadatos/propiedades de imagen y su impacto en el planificador de Nova** | Gestionar metadatos y propiedades de imágenes | M11 | **Parcial** (figura en objetivos y conceptos clave; asegurar laboratorio específico de filtrado en Nova) |
| **Compresión y conversión de imágenes** | Gestionar tipos, formatos y *backends* de imágenes | M11 | **Hueco** |
| **Caché local de imágenes en Glance** | Gestión de *backends* y rendimiento de imágenes | M11 | **Hueco** |

### Redes — Neutron (dominio COA: 30 %)

| Tema del curso (parafraseado) | Tarea oficial del COA | Módulo del repo | Estado de cobertura |
|---|---|---|---|
| Redes de proveedor y de proyecto, subredes y enrutadores virtuales | Gestionar recursos de red, crear redes externas y de proyecto, crear y conectar enrutadores | [M7](../coa/m7-networking-neutron-i.md) | Planificado |
| Espacios de nombres de red (*network namespaces*) y arquitectura capa 2 / capa 3 (OVS) | Gestionar servicios de red para un entorno virtual | M7 | Planificado |
| Grupos de seguridad, reglas, puertos e IP flotantes | Crear y asignar grupos de seguridad, gestionar interfaces e IP flotantes | [M8](../coa/m8-networking-neutron-ii.md) | Planificado |
| **Proxy y agente de metadatos** (flujo hacia `169.254.169.254` y diagnóstico) | Gestionar servicios de red para un entorno virtual | M7 / M8 | **Hueco** (se menciona en arquitectura de M1, pero no aparece en los objetivos ni en los laboratorios de M7/M8) |
| **Límites de ancho de banda y políticas de calidad de servicio (QoS)** | Gestionar servicios de red y puertos | M7 / M8 | **Hueco** |

### Cómputo — Nova (dominio COA: 35 %)

| Tema del curso (parafraseado) | Tarea oficial del COA | Módulo del repo | Estado de cobertura |
|---|---|---|---|
| Ciclo de vida de instancias, *flavors*, pares de claves SSH, acceso SSH y consolas | Crear y gestionar *flavors*, instancias, claves SSH, acceso SSH y consolas | [M5](../coa/m5-compute-nova-i.md) | Planificado |
| Cuotas de cómputo e instantáneas de instancias | Gestionar cuotas e instantáneas de instancias | [M6](../coa/m6-compute-nova-ii.md) | Planificado |
| **Grupos de servidores (*server groups*: afinidad y antiafinidad)** | Crear y gestionar instancias con reglas de ubicación | M5 / M6 | **Hueco** |
| **Precarga de imágenes en nodos de cómputo** | Gestión avanzada de instancias y caché en hipervisores | M5 / M6 | **Hueco** |
| **Migración en vivo (*live migration*) entre nodos de cómputo** | Gestión operativa de instancias (requiere dos nodos de cómputo) | M6 | **Hueco** (M6 solo preveía agregados y zonas; añadir migración cuando exista `compute02`) |
| **Estadísticas e inventario de recursos mediante Placement** (`osc-placement`) | Diagnóstico de capacidad y planificación de cómputo | M5 / M6 | **Hueco** (mencionado en M1, ausente en los objetivos y prácticas de M5/M6) |

### Almacenamiento de bloques — Cinder (dominio COA: 10 %)

| Tema del curso (parafraseado) | Tarea oficial del COA | Módulo del repo | Estado de cobertura |
|---|---|---|---|
| Backend LVM, creación, adjunto, montaje, cuotas, instantáneas y copias de seguridad | Crear, adjuntar y montar volúmenes; gestionar cuotas, instantáneas y copias de seguridad | [M9](../coa/m9-block-storage-cinder.md) | Planificado |
| **Tipos de volumen (*volume types*) y especificaciones** | Crear y gestionar volúmenes | M9 | **Parcial** (figura en el objetivo 5 de M9; completar con `retype` y especificaciones de QoS al redactar M9) |
| **Volúmenes de arranque (*boot from volume*)** | Crear un volumen y lanzar/gestionar instancias desde volumen | M9 y M5 | **Hueco** |
| **Borrado diferido (*deferred deletion* / papelera de Cinder)** | Gestión del ciclo de vida de volúmenes | M9 | **Hueco** |
| **Migración de volúmenes entre *backends*** | Gestión avanzada de volúmenes y *backends* | M9 | **Hueco** |

### Almacenamiento de objetos — Swift (dominio COA: 5 %)

| Tema del curso (parafraseado) | Tarea oficial del COA | Módulo del repo | Estado de cobertura |
|---|---|---|---|
| *(No destacado en el resumen consultado de OS220)* | Subir y gestionar archivos en contenedores Swift y administrar permisos | [M10](../coa/m10-object-storage-swift.md) | Planificado (cobertura teórica 2026.1 + rutas prácticas opcionales; Swift fue retirado de Kolla-Ansible en 2025.1) |

### Servicios de Mirantis fuera de los dominios oficiales del COA

Verificados contra [openstack.org/coa/requirements](https://www.openstack.org/coa/requirements/) el
**2026-12-22**: ninguno de estos tres bloques aparece en la lista oficial de dominios ni tareas del
examen COA. Por ello se ubican en la hoja de ruta del nivel intermedio:

| Tema del curso (parafraseado) | ¿Figura en el COA oficial? | Destino en el repositorio | Estado |
|---|---|---|---|
| **Heat** (orquestación mediante plantillas declarativas) | **No** | [OpenStack Integrator](../integrador/README.md) | Fuera de COA → Integrator |
| **Octavia** (balanceo de carga como servicio) | **No** | [OpenStack Integrator](../integrador/README.md) | Fuera de COA → Integrator |
| **Ceilometer y Aodh** (telemetría, medición y alarmas) | **No** | [OpenStack Integrator](../integrador/README.md) | Fuera de COA → Integrator |

---

## 3. Resumen de huecos a incorporar al desarrollar M4–M11

Al redactar las fases E4–E6, añade estas subsecciones y prácticas a los módulos COA
correspondientes:

1. **M4 (Keystone):** MFA/TOTP, políticas de seguridad de contraseñas, roles implícitos y límites
   unificados.
2. **M5 / M6 (Nova):** grupos de servidores (*server groups*), precarga de imágenes, migración en
   vivo (aprovechando un segundo nodo de cómputo) y consulta de estadísticas mediante Placement
   (`osc-placement`).
3. **M7 / M8 (Neutron):** funcionamiento y diagnóstico del proxy de metadatos y políticas QoS de
   ancho de banda.
4. **M9 (Cinder):** volúmenes de arranque (*boot from volume*), borrado diferido, `retype` de tipos
   de volumen y migración entre *backends*.
5. **M11 (Glance):** caché local de imágenes, compresión/conversión y laboratorio práctico de
   filtrado del planificador mediante propiedades de imagen.

---

## 4. Referencias

- [COA exam requirements — OpenInfra Foundation](https://www.openstack.org/coa/requirements/) (consultada el 2026-12-22) — fuente autoritativa de dominios, pesos y tareas.
- [Mirantis Training — catálogo de cursos OpenStack (OS100, OS220, OS250)](https://training.mirantis.com/) (consultada el 2026-12-17 y el 2026-12-22) — evidencia complementaria.
