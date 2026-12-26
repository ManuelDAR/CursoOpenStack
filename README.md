# Curso autodidacta de OpenStack — Preparación COA

Proyecto de formación práctica y reproducible sobre **OpenStack 2024.1 Caracal**, orientado a la
certificación **Certified OpenStack Administrator (COA)** de la OpenInfra Foundation, con perfiles
de laboratorio progresivos sobre máquinas virtuales en Hyper-V y sobre nodos físicos.

> **Nota de honestidad técnica.** Este proyecto **no garantiza aprobar la certificación**. Su
> objetivo es desarrollar y documentar competencias reales de administración. Cada procedimiento se
> clasifica como *teoría contrastada*, *propuesto*, *ejecutado* o *verificado* (consulta
> [Estado de los documentos](docs/00-estado-de-los-documentos.md)).

> **Nota sobre fuentes y verificación.** Los hechos contrastados contra documentación oficial se
> citan con URL y fecha en [Referencias oficiales](docs/referencias/referencias-oficiales.md); todo
> dato no verificado se marca con ⚠️ y se registra en
> [Pendientes y suposiciones](docs/00-requisitos-y-versiones.md#9-pendientes-y-suposiciones).

---

## Objetivos

1. Dominar los fundamentos de computación en la nube, virtualización y operación diaria de
   OpenStack.
2. Construir un laboratorio reproducible (todo en uno, multinodo virtual o nodos físicos) que cubra
   los escenarios evaluados en el examen COA.
3. Producir documentación técnica, ejercicios y evidencias que demuestren las competencias
   adquiridas.

## Cómo usar este repositorio

1. Lee [Requisitos y versiones](docs/00-requisitos-y-versiones.md) y
   [Arquitectura del laboratorio](docs/02-laboratorio/arquitectura-del-lab.md) para elegir tu perfil
   de laboratorio (A, B o C) y revisar la tabla única «Versión ↔ requisitos».
2. Sigue los módulos en orden: **M0 → M1 → M2 (m2-1 a m2-5) → M3–M12**, apoyándote en el
   [Glosario](docs/01-fundamentos/glosario.md).
3. Ejecuta las prácticas de `labs/` con los scripts de `scripts/` y archiva los resultados reales en
   `evidencias/` siguiendo la plantilla de [Evidencias](evidencias/README.md).
4. Usa los archivos `*.example` de `config/` como plantillas; nunca versiones credenciales reales.
5. Ten en cuenta que la versión de referencia del COA (**2024.1 Caracal**) se mantiene como
   **inferida** a partir de evidencia indirecta (consulta enviada a OpenInfra el 2026-12-20, sin
   respuesta a la fecha; ver
   [Requisitos y versiones](docs/00-requisitos-y-versiones.md#4-evidencia-sobre-la-versión-evaluada-en-el-examen-coa)).

**Requisitos mínimos para trabajar el repositorio:** Git, un editor Markdown, cliente SSH,
navegador Chrome o Chromium y un equipo que cumpla alguno de los tres perfiles genéricos definidos
en [Requisitos y versiones](docs/00-requisitos-y-versiones.md#1-requisitos-genéricos-de-hardware-y-perfiles-de-laboratorio).

## Estado del proyecto

| Fase | Contenido | Estado |
|---|---|---|
| **E0** | Decisiones de arquitectura del laboratorio (en dos etapas: virtual y nodos físicos) | ✅ Completada |
| **E1** | Estructura del repositorio y fundamentos ampliados (M0, M1, glosario) | ✅ Completada *(CI pendiente de `push`)* |
| **E2a** | Preparación del host Hyper-V y OpenStack todo en uno en VM (Perfil A, con Cinder y Swift) | 🔄 En curso (🟨 parcial: [evidencias M2-1 y M2-2 Pasos 1–7](evidencias/m2/README.md)) |
| **E2b** | Multinodo virtual en tres VMs (Perfil B) | ⏳ Pendiente |
| **E2c** | Preparación de nodos físicos (Perfil C) | ⏳ Pendiente |
| **E3** | Despliegue con Kolla-Ansible (E3a todo en uno · E3b multinodo virtual · E3c nodos físicos) | ⏳ Pendiente |
| **E4** | M3–M6 · APIs/CLI, Keystone y Compute | ⏳ Pendiente |
| **E5** | M7–M8 · Redes (Neutron) | ⏳ Pendiente |
| **E6** | M9–M11 · Cinder, Swift y Glance | ⏳ Pendiente |
| **E7** | M12 · Integración y exámenes simulados | ⏳ Pendiente |
| **E8** | Niveles *Integrator* y *Solution Architect* | 📋 Hoja de ruta futura |

> Ninguna fase se marca como 🟩 Verificado sin evidencia real archivada en `evidencias/`.
> E0 y E1 son fases documentales: su cierre queda completado en el repositorio a falta únicamente
> de confirmar en GitHub Actions la ejecución de `.github/workflows/quality.yml` tras el `push`.

## Resumen del laboratorio

Todos los valores concretos, fuentes y notas de compatibilidad viven en la tabla central
[Versión ↔ requisitos](docs/00-requisitos-y-versiones.md#2-versión--requisitos-caracal-20241):

| Elemento | Decisión |
|---|---|
| Versión objetivo de OpenStack | **2024.1 Caracal** (estado *Unmaintained*, solo para laboratorio aislado) — versión del examen COA **inferida**, no confirmada textualmente |
| Herramienta y rama de despliegue | **Kolla-Ansible**, rama `unmaintained/2024.1` (paquete serie `18.x`; registro de imágenes condicional —`quay.io/openstack.kolla` frente a `docker.io/kolla`— hasta archivar la prueba de M2-2 Paso 6) |
| Sistema operativo de los nodos | **Ubuntu 22.04 LTS (Jammy)** o **Ubuntu 24.04 LTS (Noble)** — ambos soportados en 2024.1 |
| Hipervisor | KVM/QEMU y libvirt; etapa previa opcional en VMs sobre Hyper-V |
| Mecanismo de red | ML2 con **Open vSwitch** (`neutron_plugin_agent: "openvswitch"`) |
| Almacenamiento | **Cinder** (LVM `cinder-volumes`) y **Swift** (3 discos dedicados XFS + anillos, 3 réplicas; dentro del alcance ejecutable) |
| Esquema de red | NIC1 = gestión/API/túnel/almacenamiento (con Internet) · NIC2 = externa/`br-ex` sin IP (red plana aislada) |
| Perfiles de hardware | **A** (todo en uno en 1 VM), **B** (multinodo en 3 VMs) y **C** (nodos físicos) |

Detalle completo en [Arquitectura del laboratorio](docs/02-laboratorio/arquitectura-del-lab.md).

---

## Índice de contenidos

### 0. Marco del proyecto

- [Requisitos y versiones](docs/00-requisitos-y-versiones.md) — tabla única «Versión ↔ requisitos», perfiles genéricos y pendientes
- [Estado de los documentos](docs/00-estado-de-los-documentos.md) — clasificación teoría contrastada / propuesto / ejecutado / verificado
- [Matriz de cobertura del examen](docs/00-cobertura-examen.md) — tareas oficiales → módulo → laboratorio → evidencia
- [Arquitectura del laboratorio](docs/02-laboratorio/arquitectura-del-lab.md) — perfiles, topología, red y almacenamiento
- [Referencias oficiales](docs/referencias/referencias-oficiales.md) — enlaces oficiales con fecha de consulta
- [Mirantis frente al examen COA](docs/referencias/mirantis-vs-coa.md) — análisis complementario de temarios externos y detección de huecos

### 1. Fundamentos — nivel COA

- [M0 · Fundamentos de cloud y virtualización](docs/01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md)
- [M1 · Visión general de OpenStack](docs/01-fundamentos/m1-vision-general-de-openstack.md)
- [Glosario de fundamentos y OpenStack](docs/01-fundamentos/glosario.md)

### 2. Laboratorio y despliegue

- [M2-1 · Host Hyper-V](docs/02-laboratorio/m2-1-host-hyperv.md) — preparación y verificación del host (E2a)
- [M2-2 · Todo en uno sobre Hyper-V](docs/02-laboratorio/m2-2-aio-hyperv.md) — OpenStack en una VM (Perfil A, E2a/E3a)
- [M2-3 · Multinodo sobre Hyper-V](docs/02-laboratorio/m2-3-multinodo-hyperv.md) — 3 VMs (Perfil B, E2b/E3b)
- [M2-4 · Preparación de nodos físicos](docs/02-laboratorio/m2-4-bare-metal-preparacion.md) — hardware físico (Perfil C, E2c)
- [M2-5 · Despliegue en nodos físicos](docs/02-laboratorio/m2-5-despliegue-bare-metal.md) — Kolla-Ansible en nodos físicos (E3c)
- [De Hyper-V a nodos físicos](docs/02-laboratorio/de-hyperv-a-bare-metal.md) — tabla de diferencias y cambios

### 3. Módulos de administración COA

| Módulo | Dominio | Peso en el examen |
|---|---|---|
| [M3](docs/coa/m3-apis-horizon-cli.md) · APIs, Horizon y CLI | Formativo | — |
| [M4](docs/coa/m4-identity-keystone.md) · Identity (Keystone) | Identity | 15 % |
| [M5](docs/coa/m5-compute-nova-i.md) · Compute I (Nova) | Compute | 35 % (M5+M6) |
| [M6](docs/coa/m6-compute-nova-ii.md) · Compute II (Nova) | Compute | 35 % (M5+M6) |
| [M7](docs/coa/m7-networking-neutron-i.md) · Networking I (Neutron) | Networking | 30 % (M7+M8) |
| [M8](docs/coa/m8-networking-neutron-ii.md) · Networking II (Neutron) | Networking | 30 % (M7+M8) |
| [M9](docs/coa/m9-block-storage-cinder.md) · Block Storage (Cinder) | Block Storage | 10 % |
| [M10](docs/coa/m10-object-storage-swift.md) · Object Storage (Swift) | Object Storage | 5 % |
| [M11](docs/coa/m11-image-management-glance.md) · Image Management (Glance) | Image Management | 5 % |
| [M12](docs/coa/m12-integracion-y-mock-exam.md) · Integración y examen simulado | — | — |

### 4. Niveles futuros (hoja de ruta)

- [OpenStack Integrator](docs/integrador/README.md) — nivel intermedio
- [OpenStack Solution Architect](docs/solution-architect/README.md) — nivel avanzado

---

## Estructura del repositorio

```text
.
├── README.md                     ← este archivo
├── LICENSE
├── CONTRIBUTING.md               ← convenciones y guía de .gitignore
├── docs/
│   ├── 00-requisitos-y-versiones.md
│   ├── 00-estado-de-los-documentos.md
│   ├── 00-cobertura-examen.md
│   ├── 01-fundamentos/           ← M0, M1 y glosario
│   ├── 02-laboratorio/           ← M2 (m2-1 … m2-5), arquitectura y transición
│   ├── coa/                      ← M3–M12
│   ├── integrador/               ← hoja de ruta futura
│   ├── solution-architect/       ← hoja de ruta futura
│   └── referencias/              ← referencias oficiales y cruce Mirantis vs COA
├── labs/                         ← laboratorios guiados por módulo
├── config/                       ← configuraciones de ejemplo (sin credenciales)
├── exams/                        ← exámenes simulados y cuestionarios (con solucionario)
├── diagrams/                     ← diagramas de arquitectura
├── evidencias/                   ← salidas y capturas verificadas
├── scripts/                      ← utilidades reproducibles (bash y PowerShell)
└── .github/                      ← integración continua de calidad y plantilla de PR
```

## Convenciones

### Clasificación de los procedimientos

| Etiqueta | Significado |
|---|---|
| 📘 **Teoría contrastada** | Contenido teórico verificado contra documentación oficial; **sin ejecución** en laboratorio |
| 🟦 **Propuesto** | Diseño documentado, todavía no ejecutado |
| 🟨 **Ejecutado** | Ejecutado en el laboratorio, pendiente de verificación independiente |
| 🟩 **Verificado** | Ejecutado y con resultado comprobado y documentado |

> 🟩 exige **ejecución comprobada**. Los documentos de teoría no pueden marcarse 🟩: usan 📘
> (consulta [Estado de los documentos](docs/00-estado-de-los-documentos.md)).

### Manejo de credenciales

**Nunca** versiones contraseñas, tokens, claves privadas, archivos `openrc` reales (incluido
`admin-openrc.sh` generado por Kolla) ni `clouds.yaml` con credenciales. Todos los ejemplos usan
marcadores de sustitución y archivos `*.example`. Las contraseñas se gestionan mediante variables
de entorno o archivos locales excluidos en [`.gitignore`](.gitignore).

### Reproducibilidad

Cada comando indica su contexto (nodo, usuario, proyecto o contenedor). Los resultados reales se
acompañan de la fecha y la versión utilizada; mientras no exista evidencia en `evidencias/`, el
procedimiento permanece como 🟦 Propuesto.

---

## Referencia del examen COA

Datos verificados en la documentación oficial de OpenInfra Foundation — consulta
[Referencias oficiales](docs/referencias/referencias-oficiales.md).

| Aspecto | Detalle |
|---|---|
| Formato | Práctico (basado en desempeño), en inglés |
| Duración | 3 horas |
| Modalidad | En línea, proctorizado con cámara web y micrófono |
| Coste | 400 USD |
| Repetición | No incluye segundo intento |
| Vigencia | 36 meses desde la aprobación |
| Herramientas | Cliente de línea de comandos de OpenStack y Horizon |
| Versión evaluada | **2024.1 Caracal (⚠️ inferida)** — consulta enviada a OpenInfra (2026-12-20), sin respuesta a la fecha |

> ℹ️ **Nota informativa sobre la versión.** La versión evaluada por el examen COA es una
> **inferencia** basada en evidencia indirecta (consulta
> [Requisitos y versiones](docs/00-requisitos-y-versiones.md#4-evidencia-sobre-la-versión-evaluada-en-el-examen-coa)).
> Este repositorio se mantiene como guía autodidacta alineada a los dominios del COA.

---

## Licencia

El contenido documental se publica bajo los términos del archivo [LICENSE](LICENSE).
