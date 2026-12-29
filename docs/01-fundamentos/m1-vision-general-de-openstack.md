# M1 · Visión general de OpenStack

> 📘 **Estado:** contenido teórico contrastado con documentación oficial. No contiene ejecución de
> laboratorio. Consulta [Estado de los documentos](../00-estado-de-los-documentos.md),
> [Requisitos y versiones](../00-requisitos-y-versiones.md) y el
> [Glosario de fundamentos y OpenStack](glosario.md).

---

## Objetivos de aprendizaje

Al terminar este módulo debes poder:

1. Explicar qué problema resuelve OpenStack, por qué surgió, cuál es su historia verificada y cómo
   se gobierna bajo la OpenInfra Foundation.
2. Ubicar los seis servicios evaluados en el examen COA y relacionarlos con los servicios
   equivalentes de una nube pública conocida.
3. Describir la arquitectura de una nube OpenStack: servicios, infraestructura compartida, reparto
   por nodos y planos de red.
4. Narrar de extremo a extremo qué ocurre cuando un usuario solicita una instancia, tanto en
   lenguaje llano como en el flujo técnico entre servicios.
5. Distinguir los modos y herramientas de despliegue, justificando por qué este curso emplea
   Kolla-Ansible sobre la rama `stable/2026.1` (Gazpacho).
6. Reconocer los dominios del examen COA y sus pesos relativos para priorizar el estudio.

## Conocimientos previos

- [M0 · Fundamentos de computación en la nube y virtualización](m0-fundamentos-cloud-y-virtualizacion.md)

---

# Parte A · Fundamentos teóricos

## A.1 Qué problema resuelve OpenStack, historia y gobernanza

### Qué problema resuelve y por qué existe

Cuando una organización necesita ofrecer servidores virtuales, redes privadas y almacenamiento bajo
demanda a decenas de equipos internos, se enfrenta a un dilema clásico. Por un lado, las grandes
nubes públicas ofrecen autoservicio inmediato y API maduras, pero implican costes recurrentes
variables, dependencia de un único proveedor (*vendor lock-in*) y, en sectores regulados
(telecomunicaciones, banca, sanidad, investigación científica o sector público), restricciones
estrictas sobre dónde residen los datos. Por otro lado, los centros de datos tradicionales con
virtualización clásica suelen carecer de API abiertas, multiinquilinato real o independencia frente
a licencias propietarias.

**OpenStack** resuelve ese problema proporcionando una plataforma **IaaS de software libre y código
abierto** (bajo licencia **Apache 2.0**) capaz de convertir hardware estándar de centro de datos en
una nube privada o pública con autoservicio, aislamiento multiinquilino y API REST abiertas. Cada
función —identidad, cómputo, redes, bloques, objetos e imágenes— se desarrolla como un proyecto
modular independiente que coopera mediante API estándar y comparte bases de datos, colas de
mensajes y cachés. No queda atado a un solo hipervisor ni a un único fabricante de red o
almacenamiento: KVM es la opción de referencia más extendida, pero la arquitectura admite diversos
controladores (*drivers*).

### Historia verificada y gobernanza

Los hitos principales del proyecto (contrastados con documentación de OpenStack y OpenInfra el
2026-12-22) son:

- **Origen conjunto (principios de 2010):** OpenStack nació de la unión de dos desarrollos
  complementarios. La **NASA**, a través de su proyecto *Nebula*, había creado el controlador de
  cómputo en Python que se convirtió en **Nova**. Al mismo tiempo, **Rackspace** planeaba liberar
  como código abierto su sistema distribuido de almacenamiento de objetos (*Cloud Files*), que dio
  origen a **Swift**.
- **Lanzamiento y primera versión (2010):** la primera cumbre de diseño se celebró en Austin
  (Texas) el **13 y 14 de julio de 2010**, el proyecto se anunció públicamente el **21 de julio de
  2010** en la conferencia OSCON y la primera versión oficial, llamada **Austin**, se publicó en
  **octubre de 2010** con dos componentes: Nova y Swift.
- **OpenStack Foundation (septiembre de 2012):** ante el crecimiento de empresas colaboradoras y la
  necesidad de una gobernanza neutral, se fundó en **septiembre de 2012** la **OpenStack
  Foundation** como entidad independiente sin ánimo de lucro encargada de la marca, la comunidad y
  los procesos técnicos.
- **OpenInfra Foundation (2020–2021):** a finales de **2020** la fundación anunció su evolución a
  **Open Infrastructure Foundation (OpenInfra Foundation)**, cambio efectivo en **2021**, para
  alojar junto a OpenStack otros proyectos de infraestructura abierta como Kata Containers, Zuul,
  StarlingX y Airship.

| Órgano o concepto de gobernanza | Función |
|---|---|
| **OpenInfra Foundation** | Entidad sin ánimo de lucro que respalda OpenStack, gestiona las marcas y administra la certificación COA |
| **Comité Técnico (TC)** | Órgano electo que supervisa los proyectos oficiales, define objetivos comunitarios transversales (como RBAC seguro) y aprueba incorporaciones o retiros |
| **PTL (*Project Team Lead*)** | Responsable técnico elegido por los colaboradores de cada proyecto para coordinar cada ciclo |
| **PTG (*Project Team Gathering*)** | Encuentro semestral de planificación técnica entre los equipos de todos los proyectos |
| **Licencia Apache 2.0** | Licencia permisiva de software libre que permite usar, modificar y distribuir el código en entornos privados o comerciales |

### Ciclo de versiones y relación con el curso

OpenStack publica **dos versiones al año** (primavera y otoño) siguiendo orden alfabético y un
identificador numérico `AAAA.1` / `AAAA.2`, alternando lanzamientos **SLURP** (*Skip Level Upgrade
Release Process*, como `2024.1`, `2025.1` y `2026.1`) con lanzamientos intermedios. En la tabla
siguiente se muestran las versiones recientes verificadas en
[releases.openstack.org](https://releases.openstack.org/) (consultada el 2026-12-26):

| Versión | Nombre | Publicación | Estado en `releases.openstack.org` | Papel en este curso |
|---|---|---|---|---|
| 2024.1 | Caracal | 2024-04-03 | *Unmaintained* (SLURP) | **Histórico** (archivado por falta de imágenes públicas en [CARACAL-2024.1-ESTADO.md](../historico/CARACAL-2024.1-ESTADO.md)); versión del examen COA **inferida** |
| 2024.2 | Dalmatian | 2024-10-02 | *End of Life* | Solo referencia histórica |
| 2025.1 | Epoxy | 2025-04-02 | *Unmaintained* (SLURP) | Solo referencia histórica (origen del salto SLURP soportado `2025.1 → 2026.1`) |
| 2025.2 | Flamingo | 2025-10-01 | *Maintained* | Solo referencia histórica |
| **2026.1** | **Gazpacho** | **2026-04-01** | ***Maintained* (SLURP hasta 2027-10-27)** | **Versión activa del laboratorio (instalación nueva)** — ver [Requisitos y versiones](../00-requisitos-y-versiones.md#4-relación-entre-la-versión-del-laboratorio-20261-y-el-examen-coa) |
| 2026.2 | Hibiscus | 2026-09-30 | *Maintained* | Solo referencia histórica |
| 2027.1 | Indri | En desarrollo | *Development* (SLURP) | Solo referencia histórica |

> **Relación con la certificación COA.** La certificación *Certified OpenStack Administrator* (COA)
> es la certificación profesional oficial ofrecida por la OpenInfra Foundation. Evalúa la operación
> diaria mediante CLI y Horizon, no la instalación del clúster. Tras archivarse Caracal 2024.1 por
> ausencia de imágenes públicas descargables, el laboratorio se prepara como una **instalación
> nueva de OpenStack 2026.1 Gazpacho** (SLURP, *Maintained*), manteniendo siempre el aislamiento y
> las medidas de higiene de laboratorio (consulta
> [Requisitos y versiones](../00-requisitos-y-versiones.md#31-ciclo-slurp-maintained-e-higiene-de-seguridad-del-laboratorio)).

### Comprueba lo aprendido (M1-A.1)

1. ¿Qué dos proyectos originales impulsaron la creación de OpenStack en 2010 y qué organizaciones
   aportaron cada uno?
2. ¿Por qué existe un Comité Técnico (TC) y líderes de proyecto (PTL) dentro de la OpenInfra
   Foundation en lugar de que una sola empresa controle OpenStack?
3. ¿Por qué el laboratorio del curso utiliza **OpenStack 2026.1 Gazpacho** (SLURP, *Maintained*)
   mediante instalación nueva en lugar de 2024.1 Caracal, y qué reglas de higiene de seguridad
   siguen siendo irrenunciables al desplegarlo?

---

## A.2 El catálogo de proyectos y equivalencias con nube pública

OpenStack reúne decenas de proyectos, pero ningún despliegue está obligado a instalarlos todos.
Para operar una nube IaaS básica —y para aprobar el examen COA— bastan **seis servicios de
dominio**, junto con el panel web **Horizon** y el servicio de inventario **Placement**.

### Proyectos del núcleo (servicios esenciales y examen COA)

| Proyecto | Identificador | Función principal |
|---|---|---|
| **Keystone** | `keystone` | Identidad como servicio: autenticación, emisión y validación de tokens, dominios, proyectos, roles y catálogo de servicios |
| **Nova** | `nova` | Cómputo: orquestación del ciclo de vida de instancias, *flavors*, pares de claves SSH, consolas y cuotas |
| **Neutron** | `neutron` | Redes como servicio: redes, subredes, enrutadores, DHCP, IP flotantes y grupos de seguridad |
| **Glance** | `glance` | Servicio de imágenes: almacenamiento, catálogo, visibilidad y metadatos de plantillas de disco |
| **Cinder** | `cinder` | Almacenamiento de bloques: volúmenes persistentes, tipos de volumen, instantáneas y copias de seguridad |
| **Swift** | `swift` | Almacenamiento de objetos: contenedores, objetos con metadatos y control de permisos HTTP |
| **Horizon** | `horizon` | Panel web gráfico que consume exactamente las mismas API REST que el cliente CLI |
| **Placement** | `placement` | Registro de inventarios y consumo de recursos físicos de los nodos de cómputo (extraído de Nova en la versión Stein y separado por completo en Train; verificado en [docs.openstack.org/placement/2026.1/](https://docs.openstack.org/placement/2026.1/) el 2026-12-26) |

### Tabla de equivalencias con un proveedor de nube pública conocido

Si ya has tenido algún contacto con **Amazon Web Services (AWS)**, esta tabla te permite situar en
segundos cada servicio núcleo de OpenStack (las equivalencias son funcionales, no idénticas en API):

| Recurso o capacidad IaaS | Servicio en OpenStack | Equivalente en AWS | Qué gestionas en la práctica |
|---|---|---|---|
| Instancias / máquinas virtuales | **Nova** | **EC2** | Lanzar, detener, redimensionar y acceder a servidores virtuales |
| Discos de bloque persistentes | **Cinder** | **EBS** | Crear volúmenes, adjuntarlos a instancias y tomar instantáneas |
| Almacenamiento de objetos | **Swift** | **S3** | Guardar archivos en contenedores y gestionar permisos de lectura/escritura |
| Red virtual, subredes y cortafuegos | **Neutron** | **VPC** | Diseñar redes privadas, enrutadores, IP flotantes y grupos de seguridad |
| Identidad, usuarios y permisos | **Keystone** | **IAM** | Administrar cuentas, proyectos, roles y tokens de acceso |
| Catálogo de imágenes de máquina | **Glance** | **AMI** | Subir, etiquetar y compartir plantillas de sistemas operativos |

### Otros proyectos relevantes (fuera del alcance del COA)

Estos proyectos amplían OpenStack hacia orquestación, balanceo, contenedores o bases de datos
gestionadas. **Ninguno forma parte de los seis dominios del examen COA** (verificado en
[openstack.org/coa/requirements](https://www.openstack.org/coa/requirements/) el 2026-12-22):

| Proyecto | Función | Ubicación en la hoja de ruta del curso |
|---|---|---|
| **Heat** | Orquestación declarativa de pilas de recursos | [Integrator](../integrador/README.md) |
| **Octavia** | Balanceo de carga como servicio (*LBaaS*) | [Integrator](../integrador/README.md) |
| **Ceilometer / Aodh** | Telemetría, recolección de métricas y alarmas | [Integrator](../integrador/README.md) |
| **Barbican** | Almacén seguro de secretos, claves y certificados | [Integrator](../integrador/README.md) |
| **Masakari** | Alta disponibilidad automática de instancias fallidas | [Integrator](../integrador/README.md) |
| **Magnum / Zun** | Clústeres de Kubernetes y contenedores como servicio | [Integrator](../integrador/README.md) |
| **Ironic** | Aprovisionamiento de servidores físicos (*bare metal*) | [Solution Architect](../solution-architect/README.md) |
| **Designate** | DNS como servicio | [Solution Architect](../solution-architect/README.md) |
| **Manila** | Sistemas de archivos compartidos en red (NFS, CephFS) | [Solution Architect](../solution-architect/README.md) |
| **Trove** | Bases de datos como servicio | Referencia general |

> **Estado contrastado en el Project Navigator (consultado el 2026-12-22):** todos los proyectos
> de la tabla superior figuran como componentes activos en
> [openstack.org/software/project-navigator/openstack-components](https://www.openstack.org/software/project-navigator/openstack-components/).
> Por el contrario, proyectos históricos que a veces aparecen en temarios antiguos —como
> **Murano**, **Searchlight**, **Senlin**, **Monasca** y **Vitrage**— ya fueron retirados o no
> figuran en el catálogo activo de componentes. Consulta siempre el *Project Navigator* antes de
> incluir un proyecto secundario en un diseño.

### Comprueba lo aprendido (M1-A.2)

1. Un compañero familiarizado con nubes públicas te pregunta qué servicios de OpenStack necesita
   para sustituir un entorno con máquinas virtuales, discos persistentes, red virtual privada y
   control de accesos. ¿Qué cuatro proyectos núcleo le indicarías y qué hace cada uno?
2. ¿Por qué **Heat**, **Octavia** y **Ceilometer/Aodh** aparecen en algunos cursos comerciales de
   administración pero en este repositorio se sitúan en la hoja de ruta de *Integrator* y no en los
   módulos COA?

---

## A.3 Arquitectura de una nube OpenStack

### Vista de servicios y sus dependencias

```text
                        ┌──────────────────────────────┐
                        │   Horizon (panel web)        │  ← interfaz gráfica
                        │   CLI / SDK / API REST       │  ← interfaz programática
                        └──────────────┬───────────────┘
                                       │ HTTP / JSON
                      ┌────────────────▼─────────────────┐
                      │   KEYSTONE (identidad)           │  ← punto de entrada obligatorio
                      │   Valida credenciales, emite     │
                      │   tokens y entrega el catálogo   │
                      └──┬───────┬──────────┬─────────┬──┘
                         │       │          │         │
                 ┌───────▼┐ ┌────▼────┐ ┌───▼───┐ ┌───▼────┐
                 │  NOVA  │ │ NEUTRON │ │GLANCE │ │ CINDER │  (+ SWIFT)
                 │ cómputo│ │  redes  │ │imagen │ │bloques │
                 └────┬───┘ └────┬────┘ └───┬───┘ └───┬────┘
                      │          │          │         │
                 ┌────▼──────────▼──────────▼─────────▼────┐
                 │      INFRAESTRUCTURA COMPARTIDA         │
                 │  MariaDB (estado) · RabbitMQ (mensajes) │
                 │  Memcached (caché) · Placement (invent.)│
                 └────────────────────┬────────────────────┘
                                      │
                 ┌────────────────────▼────────────────────┐
                 │ Hipervisores (KVM/libvirt) y backend LVM│
                 └─────────────────────────────────────────┘
```

**Lectura clave:** **Keystone es el punto de entrada obligatorio.** Ningún otro servicio atiende
una orden sin verificar un token válido emitido por Keystone. A su vez, los servicios no hablan
entre sus procesos internos solo por HTTP: utilizan **MariaDB** para persistir el estado,
**RabbitMQ** como bus de mensajería asíncrona entre APIs y trabajadores (por ejemplo, de
`nova-conductor` a `nova-compute`), **Memcached** para acelerar validaciones de tokens y sesiones,
y **Placement** para llevar la contabilidad exacta de recursos disponibles en cada hipervisor.

### Vista de nodos (arquitectura multinodo)

```text
┌───────────────────────────┐     ┌───────────────────────────┐
│   NODO CONTROLADOR        │     │   NODO(S) DE CÓMPUTO      │
│  ───────────────────────  │     │  ───────────────────────  │
│  keystone                 │     │  nova-compute             │
│  nova-api                 │◄───►│  libvirt / KVM            │
│  nova-conductor           │     │  (contenedor nova_libvirt)│
│  nova-scheduler           │     │  neutron-openvswitch-     │
│  neutron-server           │     │   agent (capa 2 OVS)      │
│  neutron L3 agent         │     │                           │
│  neutron DHCP agent       │     │  ← aquí corren las VMs    │
│  neutron metadata agent   │     │                           │
│  glance-api               │     └─────────────┬─────────────┘
│  cinder-api               │                   │
│  horizon                  │                   │
│  MariaDB · ProxySQL       │     ┌─────────────▼─────────────┐
│  RabbitMQ · Memcached     │     │   NODO DE ALMACENAMIENTO  │
│  Placement · HAProxy      │     │  ───────────────────────  │
└─────────────┬─────────────┘     │  cinder-volume (LVM)      │
              └──────────────────►│  VG cinder-volumes        │
                                  │  tgtd / iscsid            │
                                  └───────────────────────────┘
```

> **Reparto de agentes de red y almacenamiento (2026.1).** El laboratorio fija explícitamente
> `neutron_plugin_agent: "openvswitch"` (valor por defecto en Kolla-Ansible 2026.1; el antiguo
> mecanismo `linuxbridge` fue retirado; consulta
> [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261)).
> Con Open vSwitch clásico y DVR desactivado, los agentes L3, DHCP y metadatos corren en el grupo
> `network` (el controlador) y en los nodos de cómputo corre el agente OVS de capa 2. En 2026.1,
> **ProxySQL** balancea automáticamente el acceso a MariaDB y **Swift** ya no se despliega mediante
> Kolla-Ansible (retirado en 2025.1; se estudia en [M10](../coa/m10-object-storage-swift.md)).

### Planos de red

Un despliegue multinodo separa el tráfico administrativo y de túneles respecto a la red externa
donde salen las IP flotantes. Con **dos interfaces de red por nodo**, el diseño de nuestro
laboratorio sigue el esquema estándar de Kolla-Ansible:

| Plano | Propósito | En el laboratorio |
|---|---|---|
| **API y administración** | Endpoints de servicios, SSH, CLI y Horizon | **NIC1** → red de gestión con salida a Internet |
| **Túnel** | Tráfico VXLAN encapsulado entre nodos | **NIC1** (compartida con gestión en laboratorio pequeño) |
| **Almacenamiento** | Tráfico entre cómputo y Cinder (iSCSI/LVM) | **NIC1** (compartida con gestión en laboratorio pequeño) |
| **Proveedor / externa** | Red externa plana (`flat`) de la que salen las IP flotantes | **NIC2** → red aislada **sin dirección IP** en el nodo (`br-ex`) |

El host de laboratorio desde el que administras la nube necesita visibilidad hacia la red externa
para conectarte por SSH a las IP flotantes (en Hyper-V mediante una interfaz interna en
`lab-provider`, y en nodos físicos mediante una segunda NIC o ruta hacia el conmutador externo;
consulta [Arquitectura del laboratorio](../02-laboratorio/arquitectura-del-lab.md) § 4).

### Comprueba lo aprendido (M1-A.3)

1. ¿Qué papel cumplen **MariaDB**, **RabbitMQ**, **Memcached** y **Placement** en el plano de
   control de OpenStack, y por qué un fallo de RabbitMQ paraliza el lanzamiento de nuevas
   instancias?
2. En el esquema de dos interfaces de red del laboratorio, ¿qué tráfico circula por NIC1 y por qué
   NIC2 debe permanecer activa pero **sin dirección IP**?

---

## A.4 Recorrido de extremo a extremo al pedir una instancia

### Primero, en lenguaje llano

Antes de memorizar nombres de demonios y comandos, imagina la escena completa contada como si
ocurriera en un edificio de oficinas modernas.

**1. Te identificas en recepción.** Quieres abrir un puesto de trabajo nuevo. Antes de hablar con
nadie, muestras tu nombre de usuario y tu contraseña (o el archivo que los contiene) en la
recepción del edificio (**Keystone**). La recepción comprueba que eres quien dices ser, verifica a
qué departamento (proyecto) perteneces y te entrega una tarjeta temporal (**token**) junto con un
directorio telefónico que dice en qué planta atiende cada departamento (**catálogo de servicios**).

**2. Haces el pedido.** Con esa tarjeta temporal te acercas a la oficina encargada de los puestos
de trabajo (**Nova**) y entregas un formulario sencillo: «quiero un ordenador llamado `web-01`, de
tamaño pequeño (*flavor*), con Ubuntu instalado (*imagen*), conectado a la red de mi departamento y
con mi llave SSH».

**3. Comprueban si tienes permiso y saldo.** La oficina de cómputo enseña tu tarjeta temporal a
recepción para confirmar que no es falsa ni ha caducado, revisa las reglas de tu perfil (**RBAC /
`policy.yaml`**) y comprueba que tu departamento no ha superado su cupo máximo (**cuotas**).

**4. Buscan una sala con sitio libre.** El coordinador (**planificador o *scheduler***) consulta el
panel central de ocupación (**Placement**) para ver qué servidores físicos tienen CPU, memoria y
disco suficientes y cumplen los requisitos de tu imagen o zona de disponibilidad. Tras filtrar los
candidatos y puntuarlos, elige el mejor servidor de cómputo disponible.

**5. Preparan el ordenador, el disco y el cable de red.** El coordinador envía la orden por el
sistema interno de mensajería (**RabbitMQ**) al técnico destinado en el servidor elegido
(**`nova-compute`**). Ese técnico recoge el molde del sistema operativo en el almacén de plantillas
(**Glance**), pide al departamento de redes (**Neutron**) un enchufe virtual con dirección IP y
reglas de cortafuegos, y solicita al departamento de almacenamiento (**Cinder**) un disco extra si
lo pediste.

**6. Encienden el ordenador virtual y te avisan.** El técnico entrega toda esa descripción al
hipervisor (**libvirt + QEMU/KVM**), que arranca la máquina virtual real. Al arrancar por primera
vez, el sistema invitado recibe automáticamente su IP por DHCP y tu clave pública SSH mediante el
servicio de metadatos y `cloud-init`. El estado cambia a **ACTIVE** y ya puedes conectarte.

### Ahora, el flujo técnico detallado

```text
1. AUTENTICACIÓN (Keystone)
   Usuario (CLI u Horizon) envía credenciales (OS_AUTH_URL, OS_USERNAME, OS_PASSWORD…)
   ──► Keystone valida credenciales y devuelve Token + Catálogo de endpoints
   (El archivo RC no almacena el token: solo exporta variables para pedirlo)

2. PETICIÓN (Nova API)
   `openstack server create --flavor m1.tiny --image cirros --network red-privada web-01`
   ──► El cliente busca el endpoint de Compute en el catálogo y envía POST HTTP/JSON a nova-api

3. AUTORIZACIÓN Y CUOTAS
   nova-api valida el token contra Keystone, evalúa policy.yaml (RBAC) y comprueba cuotas

4. PLANIFICACIÓN (nova-scheduler + Placement)
   nova-scheduler consulta Placement → filtra nodos por capacidad, zona y propiedades de imagen
   → aplica ponderadores y selecciona un nodo de cómputo destino

5. ORQUESTACIÓN Y CREACIÓN (RabbitMQ → nova-conductor → nova-compute)
   nova-compute en el nodo elegido:
   ├── descarga la imagen desde Glance (o usa caché local)
   ├── solicita puerto, MAC e IP privada a Neutron
   ├── adjunta volumen de Cinder (si se pidió volumen o arranque desde volumen)
   └── solicita a libvirt (contenedor nova_libvirt) definir y arrancar el dominio QEMU/KVM

6. RED Y PERSONALIZACIÓN
   Neutron (agente OVS, DHCP, L3 y metadatos) conecta el puerto en br-int, aplica reglas
   de security group, entrega IP por DHCP y expone metadatos para cloud-init

7. ESTADO FINAL
   La instancia pasa a ACTIVE; accesible por consola VNC/noVNC o mediante SSH por IP flotante
```

### Puntos de fallo típicos y diagnóstico

| Paso | Fallo habitual | Comando de diagnóstico (🟦 Propuesto) |
|---|---|---|
| 1 | Archivo RC incorrecto o credenciales erróneas | `openstack token issue` |
| 3 | Rol insuficiente (`403 Forbidden`) | `openstack role assignment list --names` |
| 4 | Sin hosts capaces o cuotas agotadas | `openstack quota show`; `openstack resource provider list` y `openstack resource provider usage show <uuid>` (mediante el complemento `osc-placement`; en Nova la ruta heredada `os-hypervisors/statistics` fue eliminada en la microversión `2.88`, verificada el 2026-12-22) |
| 5 | Imagen corrupta o servicio `nova-compute` caído | `openstack image list`, `openstack compute service list` |
| 6 | Puerto caído, sin IP flotante o grupo de seguridad bloqueando | `openstack port list`, `openstack security group rule list`, `openstack network agent list` |

### Comprueba lo aprendido (M1-A.4)

1. Explica por qué el archivo `admin-openrc.sh` no «guarda el token de sesión» y qué sucede cada
   vez que ejecutas un comando `openstack` tras cargarlo con `source`.
2. Si un usuario lanza una instancia y recibe el error *No valid host was found*, ¿en qué paso del
   flujo de extremo a extremo ocurrió el fallo y qué dos comprobaciones ejecutarías primero?
3. ¿Por qué en versiones modernas de Nova (incluida Gazpacho 2026.1) conviene consultar el
   inventario de recursos en Placement (`osc-placement`) en lugar de depender de
   `openstack hypervisor stats show`?

---

## A.5 Modos y herramientas de despliegue

### Modos de despliegue

| Modo | Descripción | Ventajas | Limitaciones | Adecuación para el COA |
|---|---|---|---|---|
| **Todo en uno (*all-in-one*)** | Todos los servicios en un solo nodo (Perfil A) | Rápido y con menos consumo total | No reproduce fallos distribuidos ni tráfico entre nodos | Útil para aprender la CLI y validar el entorno inicial |
| **Multinodo** | Controlador, cómputo y almacenamiento separados (Perfiles B y C) | Reproduce la arquitectura real y el diagnóstico entre nodos | Mayor consumo de RAM y configuración de red | ✅ **Entorno objetivo del curso** |
| **En contenedores** | Cada servicio empaquetado en su contenedor (Kolla-Ansible, OpenStack-Helm) | Versiones fijables, aislamiento de dependencias y reproducibilidad | Introduce conceptos previos de contenedores y automatización | ✅ **Método elegido (Kolla-Ansible)** |
| **Hardware directo con Ironic** | OpenStack aprovisiona servidores físicos para los inquilinos | Máximo rendimiento sin virtualización | Requiere infraestructura física dedicada adicional | Fuera del alcance COA |

### Herramientas de despliegue

| Herramienta | Qué hace | Notas contrastadas (2026-12-26) |
|---|---|---|
| **Kolla-Ansible** | Despliega OpenStack en contenedores usando Ansible | ✅ **Elegida para el curso.** Rama `stable/2026.1` (serie `22.x`). Consulta todos los requisitos en [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261) |
| **OpenStack-Ansible** | Despliega servicios con Ansible sobre contenedores LXC o hosts Linux | Documentada oficialmente; fuera del alcance del laboratorio |
| **OpenStack-Helm** | Despliega OpenStack encima de un clúster Kubernetes | Documentada oficialmente; fuera del alcance del laboratorio |
| **DevStack** | Conjunto de scripts para levantar una nube de desarrollo desde el código fuente | Documentado en [docs.openstack.org/devstack/2026.1/](https://docs.openstack.org/devstack/2026.1/); modifica sustancialmente el sistema, pensado para desarrollo y pruebas rápidas (opción auxiliar si deseas practicar Swift aparte) |
| **MicroStack (Sunbeam)** | Distribución ligera de Canonical construida sobre el proyecto *Sunbeam* para estaciones y *edge* | Contrastado en documentación de Ubuntu/OpenInfra (2026-12-22); descartada aquí porque el laboratorio busca control explícito multinodo con Kolla-Ansible |
| **Kayobe** | Extiende Kolla-Ansible con Bifrost para aprovisionamiento físico completo | Fuera del alcance COA |
| **Packstack / RDO** | Despliegue con paquetes RPM sobre derivados de Enterprise Linux | No utilizada en este repositorio |

### Comprueba lo aprendido (M1-A.5)

1. ¿Qué diferencias prácticas justifican empezar por un despliegue todo en uno (Perfil A) pero
   avanzar hacia un despliegue multinodo (Perfiles B o C) antes de presentarse al examen COA?
2. Compara el propósito de **DevStack** frente a **Kolla-Ansible** y explica por qué este curso
   elige Kolla-Ansible.

---

## A.6 Los seis servicios del examen COA y su peso

Fuente: [COA exam requirements](https://www.openstack.org/coa/requirements/) (consultada el
2026-12-22). Consulta además el cruce de evidencia complementaria en
[Mirantis frente al examen COA](../referencias/mirantis-vs-coa.md).

| Servicio | Dominio del examen | Peso |
|---|---|---|
| **Nova** | Compute | **35 %** |
| **Neutron** | Networking | **30 %** |
| **Keystone** | Identity | **15 %** |
| **Cinder** | Block Storage | **10 %** |
| **Swift** | Object Storage | **5 %** |
| **Glance** | Image Management | **5 %** |

**Consecuencia metodológica:** Compute y Networking concentran el **65 %** de la puntuación del
examen. Por ello los módulos M5–M8 acumulan el mayor número de prácticas progresivas y escenarios
abiertos.

---

# Parte B · Administración práctica

> 🟦 **Propuesto.** Ninguno de estos comandos se ha ejecutado todavía. Se lanzarán en la fase E3
> tras desplegar OpenStack 2026.1 Gazpacho, archivando las salidas reales en `evidencias/2026.1/`.

## B.1 Explorar el catálogo y el estado de los servicios

> Se ejecuta en: **nodo con el entorno virtual `venv-kolla` activado y credenciales cargadas**.

```bash
# 🟦 PROPUESTO — catálogo de endpoints registrados en Keystone
openstack endpoint list

# Estado operativo servicio por servicio
openstack compute service list
openstack network agent list
openstack volume service list
openstack image list
```

## B.2 Identificar la versión desplegada

> ⚠️ `openstack --version` informa únicamente de la versión del **cliente** (`python-openstackclient`,
> `9.0.1` en Gazpacho 2026.1), **no** de la versión de los servicios del servidor. Para comprobar la
> versión real desplegada en un entorno Kolla-Ansible, usa fuentes del propio despliegue:

```bash
# 🟦 PROPUESTO — comprobar en E3 tras el despliegue
kolla-ansible --version
grep -E '^openstack_release' /etc/kolla/globals.yml
sudo docker images --format '{{.Repository}}:{{.Tag}}' | grep -i kolla | head
```

## B.3 Verificar la autenticación

```bash
# 🟦 PROPUESTO
openstack token issue          # solicita un token válido a Keystone
openstack catalog list         # lista todos los servicios y URLs disponibles
```

---

# Parte C · Laboratorios

## Laboratorio M1-01 · Cartografía de una nube OpenStack

> 🟦 **Propuesto.** Se ejecuta en E3. Archiva la evidencia real en `evidencias/2026.1/`.

| Campo | Descripción |
|---|---|
| **Objetivo** | Identificar los servicios desplegados, sus endpoints y su estado real, y compararlos con el diagrama teórico de A.3 |
| **Conocimientos necesarios** | Parte A de M1 y manejo básico de la CLI |
| **Requisitos** | Nube OpenStack 2026.1 Gazpacho operativa y credenciales cargadas (`clouds.yaml` o `admin-openrc.sh`) |
| **Arquitectura** | Despliegue multinodo del laboratorio (Perfil B o Perfil C) |
| **Procedimiento** | 1. Emitir un token. 2. Listar endpoints. 3. Consultar servicios de Nova, agentes de Neutron y servicios de Cinder. 4. Dibujar tu propio diagrama de ubicación por nodo y compararlo con A.3. |
| **Resultado esperado** | Diagrama propio y tabla de servicios con salidas reales archivadas en `evidencias/2026.1/` |
| **Comprobaciones** | Todos los servicios habilitados aparecen en `up`/`enabled` y el catálogo muestra los servicios núcleo |
| **Problemas frecuentes** | Consulta la tabla D.4 |

---

# Parte D · Evaluación

## D.1 Preguntas integradoras

*(Responde sin consultar apuntes y contrasta tus respuestas con
[exams/cuestionarios/m0-m1-solucionario.md](../../exams/cuestionarios/m0-m1-solucionario.md).)*

1. ¿Por qué Keystone se describe como el «punto de entrada obligatorio» de OpenStack y qué ocurre
   si otro servicio no puede validar un token?
2. Describe de extremo a extremo el flujo de creación de una instancia nombrando los servicios que
   intervienen y el orden aproximado en que actúan.
3. Explica las diferencias prácticas entre los planos de red de gestión/túnel (NIC1) y
   proveedor/externa (NIC2) en nuestro laboratorio.
4. ¿Qué es **Placement**, cuándo se separó de Nova y por qué es imprescindible hoy?
5. OpenStack publica dos versiones al año. ¿Por qué es importante registrar qué versión despliegas
   en tu laboratorio (2026.1 Gazpacho) y saber que la versión de referencia del COA (Caracal
   2024.1) es una inferencia?
6. ¿Qué porcentaje del examen COA suman Compute y Networking, y cómo afecta eso a tu planificación
   de estudio?
7. Explica con dos ejemplos concretos por qué «un proyecto de OpenStack no es un servicio
   obligatorio».

## D.2 Ejercicio de administración

Cuando el laboratorio esté desplegado, resuelve sin apuntes:

1. Lista todos los endpoints y anota región y URL pública de cada servicio.
2. Verifica el estado de los servicios de Nova, los agentes de Neutron y los servicios de Cinder.
3. Identifica en qué nodo físico o VM corre cada servicio.
4. Redacta una tabla comparativa frente al diagrama de A.3 destacando cualquier diferencia observada.

## D.3 Escenario práctico

> **Escenario.** Un compañero dice: «He desplegado OpenStack y todos los contenedores arrancaron,
> pero al intentar crear mi primera instancia falla». Basándote en el recorrido de A.4, redacta un
> plan ordenado de diagnóstico en seis pasos indicando en cada paso qué comando ejecutarías y qué
> descartaría su salida.

## D.4 Resolución de incidencias

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| `openstack: command not found` | Entorno virtual no activado o cliente no instalado | `which openstack` | Activar `~/venv-kolla` e instalar `python-openstackclient` con `-c https://releases.openstack.org/constraints/upper/2026.1` |
| `Missing value auth-url` o `401 Unauthorized` | Credenciales sin cargar, RC erróneo o token caducado | `openstack token issue` | Revisar `OS_AUTH_URL`, usuario, proyecto y dominio; recargar `admin-openrc.sh` o `clouds.yaml` |
| Un servicio aparece en estado `down` | Contenedor detenido o sin conexión con RabbitMQ | `openstack compute service list`; `sudo docker ps -a` | Revisar `/var/log/kolla/<servicio>/` y `docker logs`; corregir la causa y reiniciar |
| `Endpoint not found` | Servicio no desplegado o no registrado en el catálogo | `openstack endpoint list` | Desplegar el servicio o registrar su endpoint en Keystone |
| Sin hosts disponibles para crear instancias | `nova-compute` caído o sin capacidad libre en Placement | `openstack compute service list` y `openstack resource provider list` (`osc-placement`) | Comprobar `nova-compute`, `nova_libvirt` y el inventario en Placement |

---

## Referencias

- [Requisitos y versiones](../00-requisitos-y-versiones.md) — tabla única «Versión ↔ requisitos» (Gazpacho 2026.1)
- [OpenStack 2026.1 Gazpacho — releases.openstack.org](https://releases.openstack.org/gazpacho/) (consultada el 2026-12-26)
- [OpenStack Foundation / OpenInfra Foundation](https://www.openstack.org/foundation/) y [Gobernanza](https://governance.openstack.org/) (consultadas el 2026-12-22)
- [OpenStack Project Navigator](https://www.openstack.org/software/project-navigator/openstack-components/) (consultada el 2026-12-22)
- [Kolla-Ansible 2026.1 — support matrix](https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html) (consultada el 2026-12-26)
- [DevStack 2026.1](https://docs.openstack.org/devstack/2026.1/) (consultada el 2026-12-26)
- [Nova 2026.1](https://docs.openstack.org/nova/2026.1/) y [Placement 2026.1](https://docs.openstack.org/placement/2026.1/) (consultadas el 2026-12-26)
- [COA exam requirements](https://www.openstack.org/coa/requirements/) y [Certified OpenStack Administrator](https://www.openstack.org/coa/) (consultadas el 2026-12-17 y el 2026-12-22)

> Enlaza siempre la documentación de la versión activa del laboratorio (`/2026.1/`), **nunca**
> `/latest/`.

---

**Anterior:** [M0 · Fundamentos de cloud y virtualización](m0-fundamentos-cloud-y-virtualizacion.md) ·
**Glosario:** [Glosario de fundamentos y OpenStack](glosario.md) ·
**Siguiente:** [M2-1 · Host Hyper-V](../02-laboratorio/m2-1-host-hyperv.md)
