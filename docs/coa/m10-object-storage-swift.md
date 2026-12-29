# M10 · Object Storage — Swift

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E6.
> **Peso en el examen: 5 %.** Consulta [Estado de los documentos](../00-estado-de-los-documentos.md).

> **Alcance en OpenStack 2026.1 Gazpacho:** **Kolla-Ansible retiró el soporte para desplegar Swift
> en la serie `2025.1`** (ver [notas de versión 2025.1](https://docs.openstack.org/releasenotes/kolla-ansible/2025.1.html))
> y `quay.io/openstack.kolla` no publica imágenes `2026.1` de `swift-*`. OpenStack Swift (`2.37.x`)
> sigue siendo un proyecto activo en 2026.1 ([docs.openstack.org/swift/2026.1/](https://docs.openstack.org/swift/2026.1/)):
> este módulo cubre el **5 % del examen COA** mediante teoría contrastada 2026.1, referencia CLI
> completa y **dos rutas prácticas opcionales independientes de Kolla-Ansible**.

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Explicar el modelo de almacenamiento de objetos y diferenciarlo del almacenamiento de bloques
   (Cinder) y del almacenamiento de ficheros (Manila/NFS).
2. Crear y gestionar **contenedores** mediante el cliente de línea de comandos (`openstack container`).
3. Subir, descargar, listar y eliminar **objetos** junto con sus metadatos (`openstack object`).
4. Gestionar **permisos** (listas de control de acceso, público frente a privado) sobre un
   contenedor de Swift.
5. Comprender la arquitectura de Swift (*proxy servers*, *account/container/object servers*,
   anillos/*rings*, zonas/regiones y replicación) según la documentación oficial de Swift 2026.1.
6. Identificar las limitaciones del modelo de objetos frente a un sistema de archivos POSIX.

## Conocimientos necesarios

- [M0 · Almacenamiento en la nube](../01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md#almacenamiento-de-bloques-de-objetos-y-de-ficheros)
- [M3 · APIs, Horizon y CLI](m3-apis-horizon-cli.md)
- [Requisitos y versiones](../00-requisitos-y-versiones.md#alcance-de-swift-5--del-coa-en-openstack-20261)

## Contenidos del dominio oficial COA (5 %)

Fuente: [openstack.org/coa/requirements](https://www.openstack.org/coa/requirements/) (consultada el
2026-12-22, parafraseado):

- Usar el cliente de línea de comandos para subir y gestionar archivos en contenedores de Swift.
- Gestionar permisos de acceso sobre un contenedor de almacenamiento de objetos.

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Modelo de objetos (datos + metadatos + identificador único, sin jerarquía real de directorios); arquitectura de Swift 2026.1 (proxy, cuentas, contenedores, objetos y anillos); replicación y consistencia eventual; diferencia frente a Cinder y NFS |
| **B · Administración práctica** | Uso de `openstack container` / `openstack object` (con `python-openstackclient 9.0.1` y cliente `python-swiftclient 4.10.0`); creación y borrado de contenedores y objetos; metadatos; permisos de lectura/escritura (ACL público y privado, p. ej. `.r:*`, `.rlistings`); comprobación con `swift-recon` |
| **C · Laboratorios (opcionales fuera de Kolla-Ansible)** | Lab M10-01 · Crear contenedor, subir y recuperar objetos · Lab M10-02 · Gestionar permisos (ACL público/privado) de un contenedor · Lab M10-03 · **Escenario abierto** |
| **D · Evaluación** | Preguntas teóricas, ejercicios y escenario: «un objeto de un contenedor público devuelve error de acceso» |

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa |
|---|---|
| **Contenedor** | Agrupador lógico de objetos; puede configurarse como privado o con lectura pública |
| **Objeto** | Archivo completo más metadatos, accesible vía HTTP/REST |
| **Permisos (ACL)** | Controlan qué proyectos o clientes anónimos pueden leer o escribir (`X-Container-Read`, `X-Container-Write`); tarea explícita del COA |
| **Anillos (*rings*)** | Archivos compilados (`object.ring.gz`, `account.ring.gz`, `container.ring.gz`) que indican a Swift en qué dispositivos reside cada partición |
| **Cliente CLI** | Comandos `openstack container` / `openstack object` (`python-openstackclient`) y cliente `swift` |

## Rutas prácticas opcionales para 2026.1 (fuera del núcleo Kolla-Ansible)

Como Kolla-Ansible 2026.1 ya no despliega Swift, si al llegar a la fase E6 deseas ejecutar los
laboratorios prácticos de M10 contra un servicio real, existen dos alternativas soportadas
oficialmente por OpenStack 2026.1:

| Opción | Cómo funciona | Ventajas y limitaciones |
|---|---|---|
| **1 · VM auxiliar con SAIO o DevStack `2026.1`** | Máquina virtual Ubuntu 24.04 independiente (no mezclada con los nodos de Kolla-Ansible) con *Swift All-In-One* (SAIO) o [DevStack 2026.1](https://docs.openstack.org/devstack/2026.1/) habilitando `s-proxy`, `s-object`, `s-container`, `s-account` | Reproduce el servicio Swift real con `swift-ring-builder`, ACL y CLI `openstack object`/`container` sin alterar el clúster Kolla; entorno efímero solo de estudio |
| **2 · Ceph externo con RGW (API Swift/S3)** | Despliegue externo de Ceph RADOS Gateway integrado con Keystone mediante la [guía de Ceph externo de Kolla-Ansible 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/reference/storage/external-ceph-guide.html) | Expone un *endpoint* `object-store` compatible con la API de Swift dentro de la misma nube Kolla; exige recursos adicionales y conocimiento de Ceph (más cercano al nivel *Integrator*) |

---

## Referencias

- [Swift 2026.1 — documentación oficial](https://docs.openstack.org/swift/2026.1/) (consultada el 2026-12-26)
- [Kolla-Ansible 2025.1 — notas de versión (retirada de Swift)](https://docs.openstack.org/releasenotes/kolla-ansible/2025.1.html) (consultadas el 2026-12-26)
- [DevStack 2026.1](https://docs.openstack.org/devstack/2026.1/) (consultada el 2026-12-26)
