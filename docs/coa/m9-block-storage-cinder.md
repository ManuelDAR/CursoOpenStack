# M9 · Block Storage — Cinder

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E6.
> **Peso en el examen: 10 %.** Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Explicar la arquitectura de Cinder y su relación con Nova y con el backend de almacenamiento.
2. Crear, listar, modificar y eliminar volúmenes mediante CLI y Horizon.
3. **Adjuntar** un volumen a una instancia Nova y **montarlo** dentro del sistema operativo invitado.
4. Comprender la diferencia entre el adjunto a nivel de hipervisor y el montaje a nivel de SO.
5. Gestionar **tipos de volumen** y su relación con el backend.
6. Gestionar **cuotas** de volumen por proyecto.
7. Crear y restaurar **snapshots** de volumen, y comprender backup y restauración.
8. Diagnosticar un volumen que no se adjunta o no se monta.

## Conocimientos necesarios

- [M5 · Compute I](m5-compute-nova-i.md) (instancias y SSH)
- [M3 · APIs, Horizon y CLI](m3-apis-horizon-cli.md)

## Contenidos del temario de referencia (C-DAC)

> «…create and manage volumes, attach volumes to instances, create new Block Storage volume and
> mount it to a Nova instance, manage volume quotas, backup and restore volumes, manage volume
> snapshots.»

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Arquitectura de Cinder (api, scheduler, volume); backends (LVM, Ceph, NFS); tipos de volumen y QoS; modelo de adjunto; snapshots y su implementación con LVM; diferencia entre snapshot, backup e imagen |
| **B · Administración práctica** | Creación de volúmenes; adjunto y montaje; gestión de tipos; cuotas; snapshots; restauración; inspección del backend |
| **C · Laboratorios** | Lab M9-01 · Crear y adjuntar volumen · Lab M9-02 · Montaje y uso en la instancia · Lab M9-03 · Snapshot y restauración · Lab M9-04 · Gestión de cuotas · Lab M9-05 · **Escenario abierto** |
| **D · Evaluación** | Preguntas teóricas, ejercicios, escenario: «el volumen no aparece en la instancia» |

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa |
|---|---|
| **Volumen** | Almacenamiento persistente independiente del ciclo de vida de la instancia |
| **Adjuntar vs montar** | El adjunto es una operación de hipervisor; el montaje es una operación del SO invitado. El examen evalúa ambos |
| **Tipo de volumen** | Determina el backend y las características (IOPS, protocol) |
| **Cuotas** | Limitan volumen por proyecto; su agotamiento bloquea la creación |
| **Snapshot de volumen** | Copia puntual; base de la restauración |
| **Backend LVM** | El que usará este laboratorio (ver [Arquitectura del lab](../02-laboratorio/arquitectura-del-lab.md)) |

## Nota sobre el almacenamiento del laboratorio

Los laboratorios de Cinder emplean volúmenes de tamaño moderado dejando margen libre en el
almacenamiento del nodo y evitando pruebas prolongadas de escritura intensiva.

> **Prerrequisito de Kolla-Ansible 2026.1 (backend LVM):** Kolla con `enable_cinder: true` y
> `enable_cinder_backend_lvm: true` espera un **grupo de volúmenes `cinder-volumes` creado de
> antemano** en el nodo de almacenamiento (grupo `[cinder-volume-lvm]` → `storage` en multinodo, o
> la VM única en el Perfil A) y requiere **`enable_cinder_backup: false`** en el despliegue inicial
> sin Ceph (en 2026.1 `enable_cinder_backup` viene en `true` con `cinder_backup_driver: "ceph"`).
> Para practicar las copias de seguridad y restauración del COA en M9 se configura un *backend*
> `nfs` o `s3` compatible. Toda operación de particionado requiere **confirmación explícita y plan
> de reversión** (consulta [Arquitectura del laboratorio](../02-laboratorio/arquitectura-del-lab.md)
> § 5).
>
> **Ampliaciones recomendadas (evidencia complementaria):** incorporar al desarrollo de M9
> **volúmenes de arranque**, **borrado diferido** y **migración de volúmenes entre *backends***;
> ver [Mirantis frente al examen COA](../referencias/mirantis-vs-coa.md).
