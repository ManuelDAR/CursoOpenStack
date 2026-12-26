# M10 · Object Storage — Swift

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E6 y **forma parte del alcance
> ejecutable del laboratorio** (Perfil A desde E2a y Perfiles B/C en E2b/E3c).
> **Peso en el examen: 5 %.** Consulta [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Explicar el modelo de almacenamiento de objetos y diferenciarlo del almacenamiento de bloques
   (Cinder) y del almacenamiento de ficheros (Manila/NFS).
2. Crear y gestionar **contenedores** mediante el cliente de línea de comandos.
3. Subir, descargar, listar y eliminar **objetos** junto con sus metadatos.
4. Gestionar **permisos** (listas de control de acceso, público frente a privado) sobre un
   contenedor de Swift.
5. Comprender la arquitectura de Swift (*proxy servers*, *account/container/object servers* y
   anillos/*rings*) y cómo la despliega Kolla-Ansible 2024.1.
6. Identificar las limitaciones del modelo de objetos frente a un sistema de archivos POSIX.

## Conocimientos necesarios

- [M0 · Almacenamiento en la nube](../01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md#almacenamiento-de-bloques-de-objetos-y-de-ficheros)
- [M3 · APIs, Horizon y CLI](m3-apis-horizon-cli.md)
- [M2-2 · Todo en uno sobre Hyper-V](../02-laboratorio/m2-2-aio-hyperv.md) (preparación de discos XFS y anillos de Swift)

## Contenidos del dominio oficial COA (5 %)

Fuente: [openstack.org/coa/requirements](https://www.openstack.org/coa/requirements/) (consultada el
2026-12-22, parafraseado):

- Usar el cliente de línea de comandos para subir y gestionar archivos en contenedores de Swift.
- Gestionar permisos de acceso sobre un contenedor de almacenamiento de objetos.

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Modelo de objetos (datos + metadatos + identificador único, sin jerarquía real de directorios); arquitectura de Swift (proxy, cuentas, contenedores, objetos y anillos); replicación y consistencia eventual; diferencia frente a Cinder y NFS |
| **B · Administración práctica** | Uso de `openstack container` / `openstack object` (y cliente `swift`); creación y borrado de contenedores y objetos; metadatos; permisos de lectura/escritura (ACL público y privado); comprobación con `swift-recon` |
| **C · Laboratorios ejecutables** | Lab M10-01 · Crear contenedor, subir y recuperar objetos · Lab M10-02 · Gestionar permisos (ACL público/privado) de un contenedor · Lab M10-03 · **Escenario abierto** |
| **D · Evaluación** | Preguntas teóricas, ejercicios prácticos y escenario: «un objeto de un contenedor público devuelve error de acceso» |

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa |
|---|---|
| **Contenedor** | Agrupador lógico de objetos; puede configurarse como privado o con lectura pública |
| **Objeto** | Archivo completo más metadatos, accesible vía HTTP/REST |
| **Permisos (ACL)** | Controlan qué proyectos o clientes anónimos pueden leer o escribir; tarea explícita del COA |
| **Anillos (*rings*)** | Archivos compilados (`object.ring.gz`, `account.ring.gz`, `container.ring.gz`) que indican a Swift en qué dispositivos reside cada partición |
| **Cliente CLI** | Comandos `openstack container` / `openstack object` (con `python-openstackclient`) y cliente `swift` |

## Prerrequisitos de despliegue en Kolla-Ansible 2024.1

Inicialmente Swift se marcó fuera de alcance porque Kolla-Ansible exige dispositivos dedicados
etiquetados y anillos generados antes del `deploy`; ese requisito queda cubierto al añadir discos
dedicados para Swift en el nodo de almacenamiento (y en la VM del Perfil A).

- **Swift no usa LVM:** el grupo de volúmenes `cinder-volumes` es exclusivo de Cinder. Según la
  [guía de Swift de Kolla-Ansible 2024.1](https://docs.openstack.org/kolla-ansible/2024.1/reference/storage/swift-guide.html)
  (consultada el 2026-12-22), cada disco de Swift debe prepararse con tabla **GPT**, nombre de
  partición **`KOLLA_SWIFT_DATA`** y sistema de archivos **XFS** con etiqueta (`d0`, `d1`, `d2`…).
- **Anillos y `globals.yml`:** los anillos (`object`, `account`, `container`) se generan y
  rebalancean en `/etc/kolla/config/swift/` mediante `swift-ring-builder` antes de lanzar
  `kolla-ansible deploy` con `enable_swift: "yes"`.
- **Dispositivos y réplicas (decisión adoptada):** el laboratorio utiliza **3 discos dedicados y
  3 réplicas (`replicas = 3`)**, con el tamaño por disco como parámetro configurable (consulta la
  comparativa didáctica en
  [Requisitos y versiones](../00-requisitos-y-versiones.md#opciones-de-dispositivos-y-réplicas-para-swift-en-un-solo-nodo-de-almacenamiento)).
  Toda operación de particionado y formateo requiere confirmación explícita y plan de reversión.
