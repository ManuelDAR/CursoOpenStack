# M11 · Image Management — Glance

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E6.
> **Peso en el examen: 5 %.** Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Explicar la arquitectura de Glance y su relación con Nova.
2. Subir una nueva imagen al repositorio de OpenStack y gestionar su ciclo de vida.
3. Distinguir entre imagen **pública** e imagen **privada**, y comprender el efecto de cada una.
4. Gestionar **metadata** y **propiedades** de imagen, y su efecto en el scheduling.
5. Comprender los **tipos de imagen** y los backends de almacenamiento (file, RBD, Swift).
6. Exportar, migrar y portar imágenes entre nubes.
7. Comprender cómo cloud-init usa los metadatos de la imagen al lanzar instancias.

## Conocimientos necesarios

- [M5 · Compute I](m5-compute-nova-i.md) (las imágenes se usan al lanzar instancias)
- [M3 · APIs, Horizon y CLI](m3-apis-horizon-cli.md)

## Contenidos del temario de referencia (C-DAC)

> «Upload a new image to an OpenStack image repository, manage images, image metadata, image types.
> Bundling, exporting, migration and porting of images.»

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Arquitectura de Glance (api, registry); formatos de imagen (qcow2, raw, vmdk, ami); catálogo de imágenes y su visibilidad; modelo de metadata y properties; stores (file, RBD, Swift); relación con Nova y con cloud-init |
| **B · Administración práctica** | Subida de imágenes; gestión de visibilidad; properties; exportación; verificación; uso de imágenes con cloud-init |
| **C · Laboratorios** | Lab M11-01 · Subir una imagen · Lab M11-02 · Propiedades y metadata · Lab M11-03 · Imagen pública vs privada · Lab M11-04 · Exportación e **imagen personalizada con cloud-init** · Lab M11-05 · **Escenario abierto** |
| **D · Evaluación** | Preguntas teóricas, ejercicios, escenario: «la instancia no arranca con la imagen» |

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa |
|---|---|
| **Visibilidad (public/private)** | Determina qué proyectos pueden usar la imagen |
| **Properties** | Afectan al filtrado por el scheduler (p. ej. `hw_disk_bus`, `img_arch`) |
| **Metadata** | Información descriptiva de la imagen |
| **Formato (qcow2/raw)** | Afecta al rendimiento y a las capacidades de snapshot |
| **cloud-init** | Mecanismo que inyecta claves y configuración en la instancia al arrancar |

## Laboratorio destacado

> **Lab M11-04 · Imagen personalizada con cloud-init.** Construir una imagen base personalizada,
> subirla a Glance y usarla para lanzar una instancia que arranque con una configuración
> específica inyectada por cloud-init. Es el laboratorio que conecta Glance con Compute y con la
> automatización, y el más cercano a una situación real de administración.
>
> **Ampliaciones recomendadas (evidencia complementaria):** incorporar **caché local de imágenes**
> y **compresión de imágenes**, además de prácticas explícitas sobre el efecto de los metadatos de
> imagen en el planificador de Nova; ver [Mirantis frente al examen COA](../referencias/mirantis-vs-coa.md).