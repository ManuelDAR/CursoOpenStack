# Matriz de cobertura del examen COA

> 🟦 **Estado: propuesto.** Cruza las **tareas oficiales** del examen (fuente:
> [openstack.org/coa/requirements](https://www.openstack.org/coa/requirements/), consultada el
> 2026-12-22) con los módulos, laboratorios y evidencias del repositorio sobre **OpenStack 2026.1
> Gazpacho**. Los huecos se marcan con ⏳ o ❌ y se actualizan conforme avanza el proyecto. Para
> contrastar temas adicionales de formación externa, consulta
> [Mirantis frente al examen COA](referencias/mirantis-vs-coa.md).

---

## Cómo leer esta matriz

- **Tarea oficial:** paráfrasis en español de la lista oficial de tareas de OpenInfra (el examen es
  en inglés).
- **Módulo:** documento del repositorio que la cubre.
- **Laboratorio:** práctica asignada (⏳ indica que el laboratorio todavía no se ha redactado o
  ejecutado).
- **Evidencia:** archivo en `evidencias/2026.1/` que demuestra la ejecución; ❌ indica que aún no
  existe.

## Gestión de identidad — Keystone (15 %)

| Tarea oficial | Módulo | Laboratorio | Evidencia |
|---|---|---|---|
| Crear y gestionar dominios, proyectos, usuarios y roles | [M4](coa/m4-identity-keystone.md) | ⏳ `labs/m4-keystone/` | ❌ |
| Comprender las diferencias entre los roles `member` y `admin` | M4 | ⏳ | ❌ |
| Crear roles personalizados para el entorno | M4 | ⏳ | ❌ |
| Crear y gestionar archivos de política y reglas de acceso de usuario | M4 | ⏳ | ❌ |
| Crear y gestionar archivos RC (`openrc` / `clouds.yaml`) para autenticarse con Keystone | M4 / [M3](coa/m3-apis-horizon-cli.md) | ⏳ | ❌ |

## Cómputo — Nova (35 %)

| Tarea oficial | Módulo | Laboratorio | Evidencia |
|---|---|---|---|
| Crear y gestionar *flavors* | [M5](coa/m5-compute-nova-i.md) | ⏳ | ❌ |
| Crear y gestionar instancias de cómputo (lanzar, apagar, eliminar) | M5 / [M6](coa/m6-compute-nova-ii.md) | ⏳ | ❌ |
| Generar y gestionar claves SSH para conectarse a las instancias | M5 | ⏳ | ❌ |
| Acceder a una instancia mediante clave SSH | M5 | ⏳ | ❌ |
| Configurar una instancia con una IP flotante y conectarse mediante ella | M5 / [M8](coa/m8-networking-neutron-ii.md) | ⏳ | ❌ |
| Crear instancias asociadas a grupos de seguridad | M5 / M8 | ⏳ | ❌ |
| Gestionar consolas de Nova (VNC, noVNC, SPICE) | M5 | ⏳ | ❌ |
| Gestionar instantáneas (*snapshots*) de instancias | M6 | ⏳ | ❌ |
| Gestionar cuotas de instancias | M6 | ⏳ | ❌ |

## Almacenamiento de objetos — Swift (5 %)

> **Nota de alcance en 2026.1:** Kolla-Ansible retiró el soporte de despliegue de Swift en la serie
> `2025.1`. El dominio se cubre teóricamente contra la documentación oficial de Swift 2026.1 y
> documenta rutas prácticas opcionales independientes de Kolla-Ansible (VM auxiliar SAIO / DevStack
> `2026.1` o Ceph RGW externo) en [M10](coa/m10-object-storage-swift.md).

| Tarea oficial | Módulo | Laboratorio | Evidencia |
|---|---|---|---|
| Usar el cliente de línea de comandos para subir y gestionar archivos en contenedores de Swift | [M10](coa/m10-object-storage-swift.md) | ⏳ `labs/m10-swift/` *(opcional fuera de Kolla-Ansible)* | ❌ |
| Gestionar permisos sobre un contenedor en almacenamiento de objetos | M10 | ⏳ *(opcional fuera de Kolla-Ansible)* | ❌ |

## Almacenamiento de bloques — Cinder (10 %)

| Tarea oficial | Módulo | Laboratorio | Evidencia |
|---|---|---|---|
| Crear y gestionar volúmenes | [M9](coa/m9-block-storage-cinder.md) | ⏳ | ❌ |
| Adjuntar volúmenes a instancias | M9 | ⏳ | ❌ |
| Crear un nuevo volumen de bloques y montarlo dentro de una instancia Nova | M9 | ⏳ | ❌ |
| Gestionar cuotas de volúmenes | M9 | ⏳ | ❌ |
| Realizar copias de seguridad y restaurar volúmenes | M9 | ⏳ | ❌ |
| Gestionar instantáneas de volúmenes (crear, listar, recuperar) | M9 | ⏳ | ❌ |

## Redes — Neutron (30 %)

| Tarea oficial | Módulo | Laboratorio | Evidencia |
|---|---|---|---|
| Gestionar recursos de red (enrutadores, redes, subredes) | [M7](coa/m7-networking-neutron-i.md) | ⏳ | ❌ |
| Crear redes externas o públicas | M7 | ⏳ | ❌ |
| Crear redes de proyecto | M7 | ⏳ | ❌ |
| Crear enrutadores de proyecto | M7 | ⏳ | ❌ |
| Conectar enrutadores a redes públicas y de proyecto | M7 | ⏳ | ❌ |
| Gestionar servicios de red para un entorno virtual | M7 | ⏳ | ❌ |
| Gestionar cuotas de red | M7 | ⏳ | ❌ |
| Gestionar interfaces de red en instancias de cómputo | [M8](coa/m8-networking-neutron-ii.md) | ⏳ | ❌ |
| Crear y gestionar grupos de seguridad y sus reglas | M8 | ⏳ | ❌ |
| Asignar grupos de seguridad a instancias | M8 | ⏳ | ❌ |
| Crear y gestionar direcciones IP flotantes | M8 | ⏳ | ❌ |
| Asignar y desasignar direcciones IP flotantes en instancias | M8 | ⏳ | ❌ |

## Gestión de imágenes — Glance (5 %)

| Tarea oficial | Módulo | Laboratorio | Evidencia |
|---|---|---|---|
| Subir una nueva imagen al repositorio de imágenes de OpenStack | [M11](coa/m11-image-management-glance.md) | ⏳ | ❌ |
| Gestionar imágenes (añadir, actualizar, eliminar) | M11 | ⏳ | ❌ |
| Distinguir entre imágenes públicas y privadas | M11 | ⏳ | ❌ |
| Gestionar metadatos y propiedades de las imágenes | M11 | ⏳ | ❌ |
| Gestionar tipos de imagen y *backends* de almacenamiento | M11 | ⏳ | ❌ |

## Interfaces de OpenStack (transversal)

| Tarea oficial | Módulo | Laboratorio | Evidencia |
|---|---|---|---|
| Utilizar el panel web (Horizon) | M3 | ⏳ | ❌ |
| Utilizar el cliente unificado de línea de comandos (`openstack`) | M3 | ⏳ | ❌ |
| Gestionar archivos RC y `clouds.yaml` | M3 / M4 | ⏳ | ❌ |

## Habilidad transversal: diagnóstico de fallos por servicio

Aunque no figura como dominio independiente, es esencial para aprobar el examen. Debe cubrirse de
forma explícita:

| Habilidad | Dónde se cubre | Estado |
|---|---|---|
| Registros de Kolla (`/var/log/kolla/`) | [M2-2 · Diagnóstico rápido](02-laboratorio/m2-2-aio-hyperv.md#diagnóstico-rápido-de-incidencias-frecuentes-e2a) y M2-3 | ⏳ |
| `docker logs <contenedor>` | M2-2 / M2-3 | ⏳ |
| `openstack --debug` | M3 | ⏳ |
| Diagnóstico por servicio (Nova, Neutron, Cinder, Glance) | Módulos M5–M11 | ⏳ |

## Huecos detectados

1. **Ningún laboratorio de dominio COA (M3–M11) ni despliegue 2026.1 se ha ejecutado todavía**
   (todos en ⏳ / ❌): la fase **E2a** está en preparación para **OpenStack 2026.1 Gazpacho**
   (instalación nueva) con su índice en [`evidencias/2026.1/README.md`](../evidencias/2026.1/README.md).
2. **Swift (5 % del COA) fuera de Kolla-Ansible 2026.1:** al haberse retirado el despliegue de
   Swift en Kolla-Ansible `2025.1`, las prácticas de M10 requieren una ruta auxiliar opcional
   (SAIO / DevStack `2026.1` o Ceph RGW externo) si se desea ejecución real además de la cobertura
   teórica.
3. **Diagnóstico por servicio:** falta crear laboratorios prácticos específicos de resolución de
   fallos en M5–M11.
4. **Despliegue (E2/E3):** no es una tarea evaluada por el COA, pero es requisito previo de todas
   las prácticas; queda cubierto por M2-1 a M2-5 sobre 2026.1 Gazpacho.
5. **Consolas de instancia (VNC/noVNC/SPICE):** comprobar en la versión **2026.1** desplegada que
   las consolas funcionan correctamente.
6. **Copias de seguridad de Cinder en M9:** en el despliegue inicial LVM se desactiva
   `enable_cinder_backup: false` (por defecto apunta a Ceph); para cubrir la tarea COA de *backup*
   y restauración en M9 deberá configurarse un *backend* NFS o S3 compatible.
7. **Temas complementarios detectados al revisar Mirantis OS220/OS250:** varios temas prácticos
   dentro de los dominios COA (MFA/TOTP, roles implícitos, grupos de servidores, migración en vivo,
   calidad de servicio en red, proxy de metadatos, borrado diferido y migración de volúmenes, caché
   y compresión de imágenes) aún no están desarrollados en los planes de M4–M11; ver el detalle
   completo en [Mirantis frente al examen COA](referencias/mirantis-vs-coa.md).

> Actualiza esta matriz cada vez que completes un laboratorio y generes su evidencia; sustituye ❌
> por el enlace al archivo correspondiente en `evidencias/2026.1/`.
