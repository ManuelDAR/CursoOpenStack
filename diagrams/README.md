# Diagramas

Diagramas de arquitectura del laboratorio y de los servicios de OpenStack.

---

## Convención

Los diagramas se mantienen en **dos formatos** para que el repositorio sea útil tanto en GitHub
como offline:

| Formato | Archivo | Uso |
|---|---|---|
| **Fuente editable** | `.md` con bloques de código ASCII, o `.puml` / `.mmd` | Edición y versionado en Git |
| **Imagen renderizada** | `.png` / `.svg` | Visualización directa |

Se prefiere ASCII en los documentos de teoría porque se renderiza en GitHub sin herramientas
adicionales y sobrevive al paso de tiempo.

---

## Diagramas del proyecto

| Diagrama | Ubicación | Estado |
|---|---|---|
| Arquitectura de servicios OpenStack | [`docs/01-fundamentos/m1-vision-general-de-openstack.md`](../docs/01-fundamentos/m1-vision-general-de-openstack.md) § A.3 | 📘 Disponible |
| Vista de nodos multinodo | [`docs/01-fundamentos/m1-vision-general-de-openstack.md`](../docs/01-fundamentos/m1-vision-general-de-openstack.md) § A.3 | 📘 Disponible |
| Flujo de trabajo de creación de instancia | [`docs/01-fundamentos/m1-vision-general-de-openstack.md`](../docs/01-fundamentos/m1-vision-general-de-openstack.md) § A.4 | 📘 Disponible |
| Topología física del laboratorio | [`docs/02-laboratorio/arquitectura-del-lab.md`](../docs/02-laboratorio/arquitectura-del-lab.md) § 3 | 🟦 Propuesto |
| Planos de red | [`docs/02-laboratorio/arquitectura-del-lab.md`](../docs/02-laboratorio/arquitectura-del-lab.md) § 4 | 🟦 Propuesto |
| Diagramas por servicio (Nova, Neutron, Keystone…) | — | ⏳ Pendientes |

## Diagramas por módulo (previstos)

| Módulo | Diagrama previsto |
|---|---|
| M0 | Cadena Nova → libvirt → QEMU/KVM (ya en M0) |
| M4 | Jerarquía de dominios, proyectos y roles en Keystone |
| M5/M6 | Ciclo de vida de una instancia |
| M7/M8 | Planos de red de Neutron: provider, selfservice, router, floating IP |
| M9 | Flujo de volumen: crear → adjuntar → montar → snapshot → restaurar |
| M11 | Flujo de imagen: subir → publicar → usar al lanzar |

## Herramientas

| Herramienta | Uso | Instalación |
|---|---|---|
| PlantUML | Diagramas de secuencia y componentes | Requiere Java + plugin |
| Mermaid | Diagramas en markdown (soportado por GitHub) | Integrado en GitHub |
| draw.io / diagrams.net | Diagramas de red y arquitectura | Aplicación de escritorio |

> **Decisión de alcance:** no se instalará ninguna herramienta de diagramas sin autorización.
> Mientras tanto, los diagramas se mantienen en ASCII dentro de los documentos markdown, que se
> renderiza nativamente en GitHub.
