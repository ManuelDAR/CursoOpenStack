# Glosario de fundamentos y OpenStack

> 📘 **Estado:** contenido teórico contrastado con documentación oficial. Reúne **84 términos**
> clave ordenados alfabéticamente en español, con su equivalente en inglés entre paréntesis y un
> enlace a la sección del repositorio donde se explican en profundidad.

---

## A

- **Acceso amplio por red (*Broad Network Access*):** característica esencial del NIST SP 800-145
  según la cual los recursos de la nube están disponibles a través de la red mediante protocolos y
  clientes estándar. Ver [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#las-cinco-características-esenciales).
- **Agrupación de recursos (*Resource Pooling*):** fondo común de recursos físicos que el proveedor
  asigna y reasigna dinámicamente entre múltiples inquilinos según la demanda. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#las-cinco-características-esenciales).
- **Alcance (*Scope*):** ámbito sobre el cual se concede un rol en Keystone y se evalúa un token:
  proyecto, dominio o sistema. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#control-de-acceso-basado-en-roles-rbac) y
  [Requisitos y versiones](../00-requisitos-y-versiones.md#38-keystone-y-políticas-rbac-en-20261-gazpacho).
- **Almacenamiento de bloques (*Block Storage*):** almacenamiento de volúmenes crudos de tamaño
  fijo que se adjuntan a una instancia y requieren formateo y montaje en el SO invitado; en
  OpenStack lo provee Cinder. Ver
  [M0 · A.4](m0-fundamentos-cloud-y-virtualizacion.md#almacenamiento-de-bloques-de-objetos-y-de-ficheros).
- **Almacenamiento de ficheros (*File Storage*):** almacenamiento compartido en red con jerarquía
  de carpetas y protocolos como NFS o SMB/CIFS accesible por múltiples instancias a la vez; en
  OpenStack corresponde a Manila. Ver
  [M0 · A.4](m0-fundamentos-cloud-y-virtualizacion.md#almacenamiento-de-bloques-de-objetos-y-de-ficheros).
- **Almacenamiento de objetos (*Object Storage*):** almacenamiento plano accesible vía HTTP/REST
  que guarda archivos completos con metadatos e identificador único dentro de contenedores; en
  OpenStack lo provee Swift. Ver
  [M0 · A.4](m0-fundamentos-cloud-y-virtualizacion.md#almacenamiento-de-bloques-de-objetos-y-de-ficheros).
- **Alta disponibilidad (*High Availability*, HA):** diseño arquitectónico sin puntos únicos de
  fallo que mantiene el servicio operativo ante la caída de un componente mediante redundancia y
  quórum. Ver [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#alta-disponibilidad).
- **Ansible (*Ansible*):** herramienta de automatización declarativa e idempotente sin agentes,
  escrita en Python, sobre la que se construye Kolla-Ansible. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#contenedor-e-idempotencia) y
  [Requisitos y versiones](../00-requisitos-y-versiones.md#33-kolla-ansible-22x-nueva-cli-en-python-ansible-1213-y-venv).
- **API REST (*Representational State Transfer API*):** interfaz de programación sobre HTTP/HTTPS
  que manipula recursos identificados por URL mediante verbos estándar (`GET`, `POST`, `PUT`,
  `DELETE`) y mensajes JSON. Ver [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#api-rest-http-y-json).
- **Archivo RC (*OpenRC File*):** archivo de variables de entorno (`OS_AUTH_URL`, `OS_USERNAME`,
  etc.) que configura el cliente `openstack` para solicitar tokens a Keystone; nunca debe
  versionarse con contraseñas reales. Ver [M1 · A.4](m1-vision-general-de-openstack.md#a4-recorrido-de-extremo-a-extremo-al-pedir-una-instancia).
- **Autenticación (*Authentication*):** proceso de verificar la identidad de un usuario o servicio
  antes de emitirle un token de acceso en Keystone. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#control-de-acceso-basado-en-roles-rbac).
- **Autorización (*Authorization*):** verificación de si un usuario autenticado posee los roles y
  permisos exigidos por la política (`policy.yaml`) para ejecutar una acción. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#control-de-acceso-basado-en-roles-rbac).
- **Autoservicio bajo demanda (*On-Demand Self-Service*):** capacidad del consumidor de solicitar y
  obtener recursos en la nube de forma automática sin intervención humana del proveedor. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#las-cinco-características-esenciales).

## C

- **CaaS (*Containers as a Service*):** modelo de servicio entre IaaS y PaaS en el que el proveedor
  gestiona la infraestructura y la plataforma de orquestación de contenedores y el cliente aporta
  sus imágenes y despliegues. Ver [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#dónde-encajan-caas-y-faas).
- **Capa 2 (*Layer 2*, L2):** capa de enlace de datos encargada de conmutar tramas dentro de una
  misma red local mediante direcciones MAC. Ver [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#capa-2-l2-y-capa-3-l3).
- **Capa 3 (*Layer 3*, L3):** capa de red encargada de encaminar paquetes IP entre distintas
  subredes mediante enrutadores y tablas de rutas. Ver
  [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#capa-2-l2-y-capa-3-l3).
- **Catálogo de servicios (*Service Catalog*):** registro mantenido por Keystone que lista todos
  los servicios activos de la nube y sus direcciones URL (*endpoints*) por región e interfaz. Ver
  [M1 · A.3](m1-vision-general-de-openstack.md#a3-arquitectura-de-una-nube-openstack).
- **Cinder (*Cinder*):** servicio oficial de almacenamiento de bloques de OpenStack (10 % del
  examen COA). Ver [M1 · A.2](m1-vision-general-de-openstack.md#a2-el-catálogo-de-proyectos-y-equivalencias-con-nube-pública) y
  [M9](../coa/m9-block-storage-cinder.md).
- **cloud-init (*cloud-init*):** herramienta estándar ejecutada en el primer arranque de una
  instancia para inyectar claves SSH, nombre de host, red y scripts iniciales desde el servicio de
  metadatos. Ver [M1 · A.4](m1-vision-general-de-openstack.md#a4-recorrido-de-extremo-a-extremo-al-pedir-una-instancia).
- **Comité Técnico (*Technical Committee*, TC):** órgano electo que supervisa los proyectos
  oficiales y los objetivos técnicos transversales de OpenStack. Ver
  [M1 · A.1](m1-vision-general-de-openstack.md#a1-qué-problema-resuelve-openstack-historia-y-gobernanza).
- **Contenedor (*Container*):** proceso Linux aislado mediante *namespaces* y *cgroups* que
  comparte el kernel del host y se ejecuta a partir de una imagen inmutable con sus dependencias.
  Ver [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#contenedor-e-idempotencia).
- **Control de acceso basado en roles (*Role-Based Access Control*, RBAC):** modelo de autorización
  que concede permisos a roles reutilizables y asigna esos roles a usuarios dentro de un alcance.
  Ver [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#control-de-acceso-basado-en-roles-rbac).
- **Copia de seguridad (*Backup*):** copia completa e independiente de un volumen almacenada en un
  repositorio separado del *backend* original para sobrevivir a fallos físicos. Ver
  [M0 · A.4](m0-fundamentos-cloud-y-virtualizacion.md#volúmenes-instantáneas-snapshots-y-copias-de-seguridad-backups).
- **Cuota (*Quota*):** límite máximo de recursos (instancias, vCPU, RAM, volúmenes, redes, IP
  flotantes) que un proyecto puede consumir simultáneamente. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#cuotas).

## D

- **DHCP (*Dynamic Host Configuration Protocol*):** protocolo que asigna automáticamente dirección
  IP, máscara, puerta de enlace y servidores DNS a cada instancia al arrancar. Ver
  [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#dhcp-nat-direcciones-ip-flotantes-y-grupos-de-seguridad).
- **Dirección IP flotante (*Floating IP*):** dirección perteneciente a la red externa que Neutron
  asocia mediante NAT 1:1 a un puerto privado para hacer alcanzable una instancia desde fuera. Ver
  [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#dhcp-nat-direcciones-ip-flotantes-y-grupos-de-seguridad).
- **Dominio (*Domain*):** frontera administrativa de alto nivel en Keystone que agrupa proyectos,
  usuarios y grupos de forma aislada. Ver [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#modelo-de-responsabilidad-compartida-y-multiinquilinato) y
  [M4](../coa/m4-identity-keystone.md).

## E

- **Elasticidad rápida (*Rapid Elasticity*):** capacidad de ampliar y reducir recursos con rapidez
  para ajustarse a subidas y bajadas temporales de la demanda. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#elasticidad-frente-a-escalabilidad).
- **Endpoint (*Endpoint*):** dirección URL de red (pública, interna o de administración) donde un
  servicio de OpenStack expone su API REST. Ver
  [M1 · A.3](m1-vision-general-de-openstack.md#a3-arquitectura-de-una-nube-openstack).
- **Entorno virtual de Python (*Python Virtual Environment*, `venv`):** directorio aislado con su
  propio intérprete y paquetes Python donde se instalan `kolla-ansible`, `ansible-core` y
  `python-openstackclient` sin alterar el sistema. Ver
  [Requisitos y versiones](../00-requisitos-y-versiones.md#33-kolla-ansible-22x-nueva-cli-en-python-ansible-1213-y-venv).
- **Escalabilidad (*Scalability*):** capacidad arquitectónica de un sistema para absorber mayor
  carga de forma sostenida añadiendo capacidad vertical u horizontalmente. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#elasticidad-frente-a-escalabilidad).

## F

- **FaaS (*Functions as a Service*):** modelo de servicio entre PaaS y SaaS en el que el cliente
  despliega funciones ejecutadas bajo demanda ante eventos sin gestionar servidores ni procesos
  permanentes. Ver [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#dónde-encajan-caas-y-faas).
- **Flavor (*Flavor*):** plantilla de recursos virtuales definida en Nova que fija el número de
  vCPU, la memoria RAM y el tamaño de disco efímero de una instancia. Ver
  [M0 · A.3](m0-fundamentos-cloud-y-virtualizacion.md#a3-máquina-virtual-instancia-imagen-y-flavor).

## G

- **Ganado (*Cattle*):** filosofía de operación donde los servidores son idénticos, automatizados y
  reemplazables ante cualquier fallo en lugar de repararse manualmente. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#mascotas-frente-a-ganado).
- **Glance (*Glance*):** servicio oficial de gestión y catálogo de imágenes de disco de OpenStack
  (5 % del examen COA). Ver [M1 · A.2](m1-vision-general-de-openstack.md#a2-el-catálogo-de-proyectos-y-equivalencias-con-nube-pública) y
  [M11](../coa/m11-image-management-glance.md).
- **Grupo de seguridad (*Security Group*):** cortafuegos virtual con estado aplicado a los puertos
  de las instancias mediante reglas de permiso de entrada y salida en Neutron. Ver
  [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#dhcp-nat-direcciones-ip-flotantes-y-grupos-de-seguridad).
- **Grupo de volúmenes (*Volume Group*, VG):** fondo común de almacenamiento creado en LVM a partir
  de uno o más volúmenes físicos; Kolla espera `cinder-volumes` para el backend LVM de Cinder. Ver
  [M0 · A.4](m0-fundamentos-cloud-y-virtualizacion.md#tecnologías-de-almacenamiento-presentes-en-el-laboratorio).

## H

- **Hardware directo (*Bare Metal*):** servidor físico en el que el sistema operativo corre
  directamente sobre el hardware sin capa de hipervisor intermedia. Ver
  [M0 · A.2](m0-fundamentos-cloud-y-virtualizacion.md#virtualización-frente-a-contenedores-frente-a-hardware-directo-bare-metal).
- **Hipervisor (*Hypervisor* / *Virtual Machine Monitor*, VMM):** capa que crea, ejecuta y aísla
  máquinas virtuales repartiendo los recursos de un servidor físico (tipo 1 sobre hardware o tipo 2
  sobre SO anfitrión). Ver [M0 · A.2](m0-fundamentos-cloud-y-virtualizacion.md#hipervisor-tipos-1-y-2-y-virtualización-anidada).
- **Horizon (*Horizon*):** panel de control web oficial de OpenStack que consume las mismas API
  REST que el cliente de línea de comandos. Ver
  [M1 · A.2](m1-vision-general-de-openstack.md#a2-el-catálogo-de-proyectos-y-equivalencias-con-nube-pública).
- **HTTP (*Hypertext Transfer Protocol*):** protocolo de solicitud-respuesta sobre el que operan
  todas las API REST de OpenStack, con verbos (`GET`, `POST`, `DELETE`) y códigos de estado. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#api-rest-http-y-json).

## I

- **IaaS (*Infrastructure as a Service*):** modelo de servicio en el que el proveedor ofrece
  cómputo, almacenamiento y redes virtuales y el cliente gestiona el sistema operativo, los datos y
  las aplicaciones; OpenStack es IaaS. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#infraestructura-como-servicio-iaas).
- **Idempotencia (*Idempotency*):** propiedad por la cual aplicar la misma operación o receta una o
  varias veces produce exactamente el mismo estado final sin efectos secundarios duplicados. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#contenedor-e-idempotencia).
- **Imagen (*Image*):** plantilla de disco inmutable (p. ej. `qcow2` o `raw`) registrada en Glance
  que contiene un sistema operativo base listo para lanzar instancias. Ver
  [M0 · A.3](m0-fundamentos-cloud-y-virtualizacion.md#a3-máquina-virtual-instancia-imagen-y-flavor).
- **Instancia (*Instance* / *Server*):** máquina virtual aprovisionada y gestionada por Nova dentro
  de un proyecto a partir de una imagen, un *flavor* y una red. Ver
  [M0 · A.3](m0-fundamentos-cloud-y-virtualizacion.md#a3-máquina-virtual-instancia-imagen-y-flavor).
- **Instantánea (*Snapshot*):** captura puntual del estado de un volumen o de una instancia en un
  momento dado, normalmente dependiente del *backend* original y distinta de una copia de
  seguridad. Ver [M0 · A.4](m0-fundamentos-cloud-y-virtualizacion.md#volúmenes-instantáneas-snapshots-y-copias-de-seguridad-backups).

## J

- **JSON (*JavaScript Object Notation*):** formato ligero de intercambio de datos estructurados en
  pares clave-valor usado en las peticiones y respuestas de las API REST de OpenStack. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#api-rest-http-y-json).

## K

- **Keystone (*Keystone*):** servicio oficial de identidad de OpenStack encargado de autenticación,
  tokens, roles y catálogo de servicios (15 % del examen COA). Ver
  [M1 · A.2](m1-vision-general-de-openstack.md#a2-el-catálogo-de-proyectos-y-equivalencias-con-nube-pública).
- **Kolla-Ansible (*Kolla-Ansible*):** herramienta oficial de OpenStack que despliega cada servicio
  en contenedores Docker o Podman mediante recetas de Ansible. Ver
  [M1 · A.5](m1-vision-general-de-openstack.md#a5-modos-y-herramientas-de-despliegue) y
  [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261).
- **KVM (*Kernel-based Virtual Machine*):** módulo del kernel Linux que convierte al kernel en un
  hipervisor tipo 1 y expone `/dev/kvm` aprovechando Intel VT-x o AMD-V. Ver
  [M0 · A.2](m0-fundamentos-cloud-y-virtualizacion.md#kvm-qemu-y-libvirt).

## L

- **libvirt (*libvirt*):** capa de abstracción, demonio (`libvirtd`) y herramienta de consola
  (`virsh`) que gestiona el ciclo de vida de máquinas virtuales sobre KVM/QEMU; en Kolla corre en
  el contenedor `nova_libvirt`. Ver [M0 · A.2](m0-fundamentos-cloud-y-virtualizacion.md#kvm-qemu-y-libvirt).
- **LVM (*Logical Volume Manager*):** gestor de volúmenes lógicos de Linux (PV, VG y LV) usado como
  *backend* de referencia para Cinder en el laboratorio. Ver
  [M0 · A.4](m0-fundamentos-cloud-y-virtualizacion.md#tecnologías-de-almacenamiento-presentes-en-el-laboratorio).

## M

- **Máquina virtual (*Virtual Machine*, VM):** entorno computacional virtualizado que ejecuta su
  propio kernel y sistema operativo aislado sobre un hipervisor. Ver
  [M0 · A.3](m0-fundamentos-cloud-y-virtualizacion.md#a3-máquina-virtual-instancia-imagen-y-flavor).
- **Mascota (*Pet*):** servidor único configurado artesanalmente cuya pérdida obliga a repararlo a
  mano en lugar de sustituirlo automáticamente. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#mascotas-frente-a-ganado).
- **Multiinquilinato (*Multi-Tenancy*):** arquitectura que permite que múltiples proyectos u
  organizaciones compartan una misma infraestructura física con aislamiento lógico de recursos,
  redes y permisos. Ver [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#modelo-de-responsabilidad-compartida-y-multiinquilinato).

## N

- **NAT (*Network Address Translation*):** traducción de direcciones IP en un enrutador: SNAT para
  que instancias privadas salgan hacia fuera y DNAT para dirigir tráfico entrante hacia una IP
  privada. Ver [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#dhcp-nat-direcciones-ip-flotantes-y-grupos-de-seguridad).
- **Neutron (*Neutron*):** servicio oficial de redes virtuales de OpenStack (30 % del examen COA).
  Ver [M1 · A.2](m1-vision-general-de-openstack.md#a2-el-catálogo-de-proyectos-y-equivalencias-con-nube-pública).
- **Nova (*Nova*):** servicio oficial de cómputo de OpenStack que orquesta el ciclo de vida de las
  instancias sin virtualizar directamente por sí mismo (35 % del examen COA). Ver
  [M1 · A.2](m1-vision-general-de-openstack.md#a2-el-catálogo-de-proyectos-y-equivalencias-con-nube-pública).
- **Nube híbrida (*Hybrid Cloud*):** composición interconectada de dos o más nubes independientes
  (privada, comunitaria o pública) con portabilidad de datos o cargas. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#los-cuatro-modelos-de-despliegue).
- **Nube privada (*Private Cloud*):** nube aprovisionada para uso exclusivo de una única
  organización, alojada en sus instalaciones o en las de un tercero. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#los-cuatro-modelos-de-despliegue).
- **Nube pública (*Public Cloud*):** nube abierta al público general u organizaciones
  independientes operada por un proveedor comercial en sus centros de datos. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#los-cuatro-modelos-de-despliegue).

## O

- **Open vSwitch (*Open vSwitch*, OVS):** conmutador virtual programable empleado por defecto por
  Neutron (`neutron_plugin_agent: "openvswitch"`) en nuestro laboratorio OpenStack 2026.1 Gazpacho.
  Ver [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#puente-linux-linux-bridge-y-open-vswitch-ovs).
- **OpenInfra Foundation (*Open Infrastructure Foundation*):** organización sin ánimo de lucro
  sucesora de la OpenStack Foundation que respalda OpenStack y gestiona el examen COA. Ver
  [M1 · A.1](m1-vision-general-de-openstack.md#a1-qué-problema-resuelve-openstack-historia-y-gobernanza).

## P

- **PaaS (*Platform as a Service*):** modelo de servicio en el que el proveedor gestiona la
  infraestructura, el sistema operativo y el entorno de ejecución, y el cliente despliega solo su
  código y sus datos. Ver [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#plataforma-como-servicio-paas).
- **Placement (*Placement*):** servicio independiente (extraído de Nova en Stein y separado en
  Train) que registra el inventario y consumo de recursos físicos de los nodos de cómputo. Ver
  [M1 · A.2](m1-vision-general-de-openstack.md#a2-el-catálogo-de-proyectos-y-equivalencias-con-nube-pública).
- **Plano de control (*Control Plane*):** conjunto de servicios de API, autenticación,
  planificación, base de datos y mensajería que reciben órdenes y coordinan el estado de la nube.
  Ver [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#plano-de-control-frente-a-plano-de-datos).
- **Plano de datos (*Data Plane*):** componentes que ejecutan realmente las instancias, mueven el
  tráfico de red de los usuarios y atienden las operaciones de disco. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#plano-de-control-frente-a-plano-de-datos).
- **Proyecto (*Project* / *Tenant*):** unidad básica de aislamiento, propiedad de recursos y cuotas
  para un equipo o departamento dentro de un dominio de Keystone. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#modelo-de-responsabilidad-compartida-y-multiinquilinato).
- **Puente Linux (*Linux Bridge*):** conmutador Ethernet en software integrado en el kernel Linux
  que une interfaces virtuales y físicas en capa 2 (el mecanismo ML2 `linuxbridge` de Neutron fue
  retirado en OpenStack 2026.1; el laboratorio usa Open vSwitch). Ver
  [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#puente-linux-linux-bridge-y-open-vswitch-ovs).

## Q

- **QEMU (*Quick Emulator*):** emulador de dispositivos y ejecutor de máquinas virtuales en espacio
  de usuario; funciona a velocidad casi nativa con KVM o mediante traducción lenta por software
  (TCG) sin KVM. Ver [M0 · A.2](m0-fundamentos-cloud-y-virtualizacion.md#kvm-qemu-y-libvirt).

## R

- **Red autoservicio (*Self-Service Network* / *Tenant Network*):** red privada aislada (por lo
  general encapsulada con VXLAN) que los usuarios de cada proyecto crean por sí mismos en Neutron.
  Ver [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#vlan-y-vxlan).
- **Red de proveedor (*Provider Network*):** red virtual de Neutron mapeada directamente sobre una
  red física existente (como una red plana `flat` o VLAN), creada habitualmente por el
  administrador. Ver [M1 · A.3](m1-vision-general-de-openstack.md#a3-arquitectura-de-una-nube-openstack) y
  [Arquitectura del laboratorio](../02-laboratorio/arquitectura-del-lab.md#4-red).
- **Región (*Region*):** despliegue independiente de servicios OpenStack con su propio conjunto de
  endpoints en el catálogo de Keystone, habitual para separar ubicaciones geográficas. Ver
  [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#región-y-zona-de-disponibilidad).
- **Responsabilidad compartida (*Shared Responsibility Model*):** división de obligaciones por la
  cual el proveedor protege la infraestructura de la nube y el cliente protege sus instancias,
  reglas de acceso y datos. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#modelo-de-responsabilidad-compartida-y-multiinquilinato).

## S

- **SaaS (*Software as a Service*):** modelo de servicio en el que el proveedor ofrece una
  aplicación final lista para usar (p. ej. correo web) y el cliente no administra infraestructura ni
  sistema operativo. Ver [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#software-como-servicio-saas).
- **Servicio medido (*Measured Service*):** característica esencial del NIST SP 800-145 por la que
  el consumo de recursos se mide y controla de forma automática y transparente. Ver
  [M0 · A.1](m0-fundamentos-cloud-y-virtualizacion.md#las-cinco-características-esenciales).
- **Sobrecompromiso (*Overcommit*):** asignación agregada de más recursos virtuales (sobre todo
  vCPU) que recursos físicos presentes en el host, aprovechando que las VMs rara vez saturan a la
  vez. Ver [M0 · A.2](m0-fundamentos-cloud-y-virtualizacion.md#virtualización-de-cpu-y-memoria).
- **Swift (*Swift*):** servicio oficial de almacenamiento de objetos de OpenStack (5 % del examen
  COA). Ver [M1 · A.2](m1-vision-general-de-openstack.md#a2-el-catálogo-de-proyectos-y-equivalencias-con-nube-pública).

## T

- **Token (*Token*):** credencial temporal emitida por Keystone tras autenticar a un usuario y
  enviada en la cabecera HTTP `X-Auth-Token` de cada petición a las API de OpenStack. Ver
  [M1 · A.4](m1-vision-general-de-openstack.md#a4-recorrido-de-extremo-a-extremo-al-pedir-una-instancia).

## V

- **Virtualización anidada (*Nested Virtualization*):** capacidad de exponer extensiones de
  virtualización de CPU dentro de una máquina virtual para ejecutar otro hipervisor en su interior.
  Ver [M0 · A.2](m0-fundamentos-cloud-y-virtualizacion.md#hipervisor-tipos-1-y-2-y-virtualización-anidada).
- **VLAN (*Virtual Local Area Network*):** segmentación lógica de redes de capa 2 sobre enlaces
  físicos mediante etiquetas IEEE 802.1Q (hasta 4094 segmentos, requiere soporte en conmutadores).
  Ver [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#vlan-y-vxlan).
- **Volumen (*Volume*):** disco de bloques persistente gestionado por Cinder cuyo ciclo de vida es
  independiente del de la instancia a la que se adjunta. Ver
  [M0 · A.4](m0-fundamentos-cloud-y-virtualizacion.md#volúmenes-instantáneas-snapshots-y-copias-de-seguridad-backups).
- **VXLAN (*Virtual Extensible LAN*):** protocolo de encapsulado que envuelve tramas Ethernet de
  capa 2 dentro de paquetes UDP/IP para crear millones de redes virtuales superpuestas entre nodos.
  Ver [M0 · A.5](m0-fundamentos-cloud-y-virtualizacion.md#vlan-y-vxlan).

## Z

- **Zona de disponibilidad (*Availability Zone*, AZ):** agrupación lógica de nodos dentro de una
  misma región utilizada para aislar dominios de fallo físicos al ubicar instancias o volúmenes.
  Ver [M0 · A.6](m0-fundamentos-cloud-y-virtualizacion.md#región-y-zona-de-disponibilidad).
