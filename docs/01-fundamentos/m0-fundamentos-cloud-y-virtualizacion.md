# M0 · Fundamentos de computación en la nube y virtualización

> 📘 **Estado:** contenido teórico contrastado con documentación oficial. No contiene ejecución de
> laboratorio. Consulta [Estado de los documentos](../00-estado-de-los-documentos.md) y apóyate en
> el [Glosario de fundamentos y OpenStack](glosario.md) siempre que necesites repasar un término.

---

## Objetivos de aprendizaje

Al terminar este módulo debes poder:

1. Explicar la definición de computación en la nube del NIST (SP 800-145): sus cinco
   características esenciales, sus tres modelos de servicio y sus cuatro modelos de despliegue.
2. Distinguir con precisión qué gestiona el proveedor y qué gestiona el cliente en un entorno
   local (*on-premise*), IaaS, PaaS y SaaS, así como ubicar CaaS, FaaS y el papel de OpenStack
   como proveedor de IaaS.
3. Diferenciar responsabilidad compartida, multiinquilinato, plano de control frente a plano de
   datos, elasticidad frente a escalabilidad, y mascotas frente a ganado.
4. Contrastar virtualización, contenedores y hardware directo (*bare metal*), y explicar cómo
   colaboran KVM, QEMU y libvirt bajo Nova.
5. Distinguir máquina virtual, instancia, imagen y *flavor*; volumen, instantánea y copia de
   seguridad; y almacenamiento de bloques, de objetos y de ficheros.
6. Explicar los conceptos de red virtual que usa Neutron (capa 2, capa 3, puente Linux, Open
   vSwitch, VLAN, VXLAN, DHCP, NAT, IP flotantes y grupos de seguridad).
7. Comprender regiones, zonas de disponibilidad, cuotas, API REST/HTTP/JSON, RBAC, alta
   disponibilidad, contenedores e idempotencia antes de entrar en M1, M2 y M3.

## Conocimientos previos

- Manejo básico de la terminal de Linux (archivos, procesos, permisos y servicios).
- Nociones elementales de redes domésticas o de oficina (dirección IP, máscara y puerta de enlace).
- Nociones elementales de discos y sistemas de archivos.

---

# Parte A · Fundamentos teóricos

## A.1 Computación en la nube (NIST SP 800-145)

La referencia internacional más citada para definir qué es —y qué no es— la computación en la nube
es la publicación **NIST Special Publication 800-145** (*The NIST Definition of Cloud Computing*,
Peter Mell y Timothy Grance, septiembre de 2011; consultada en
<https://csrc.nist.gov/pubs/sp/800/145/final> el 2026-12-22). Parafraseando ese estándar, la
computación en la nube es un modelo que permite acceder bajo demanda y a través de la red a un
conjunto compartido y configurable de recursos informáticos —redes, servidores, almacenamiento,
aplicaciones y servicios— que se aprovisionan y liberan con rapidez y con una intervención mínima
de gestión humana.

Piensa en la diferencia entre instalar un generador eléctrico diésel en el sótano de tu casa y
enchufar un electrodoméstico a la red eléctrica pública. Con el generador tienes que comprar el
equipo pensando en el pico máximo del año, mantenerlo, almacenar combustible y soportar el ruido
aunque solo enciendas una bombilla. Con la red eléctrica conectas lo que necesitas en cada instante
y el suministro se adapta al consumo. Sin embargo, tener varios servidores virtuales en un armario
del despacho que un técnico crea a mano tras recibir un correo electrónico **no** es computación en
la nube: es simplemente virtualización tradicional.

### Las cinco características esenciales

Según el NIST SP 800-145, una plataforma solo es una verdadera nube cuando cumple simultáneamente
cinco características.

**Autoservicio bajo demanda (*on-demand self-service*).** El consumidor puede solicitar y obtener
recursos de cómputo, almacenamiento o red de manera unilateral y automática, sin esperar a que un
operador humano apruebe un tique ni ejecute comandos manualmente. En OpenStack esto ocurre cuando
un usuario entra en Horizon o ejecuta `openstack server create` y recibe una instancia en segundos.
El error frecuente consiste en llamar «nube privada» a un entorno virtualizado donde cada máquina
virtual tarda tres días porque requiere tramitación manual.

**Acceso amplio por red (*broad network access*).** Las capacidades están disponibles a través de
la red y se consumen mediante protocolos estándar desde clientes heterogéneos, como un navegador
web, una terminal en un portátil o una herramienta de automatización. En OpenStack todas las
operaciones viajan sobre HTTP/HTTPS hacia las API REST de cada servicio, de modo que Horizon, el
cliente `openstack` y los scripts automáticos hablan exactamente el mismo idioma.

**Agrupación de recursos (*resource pooling*).** Los recursos físicos del proveedor se agrupan en
un fondo común (*pool*) para atender a múltiples consumidores a la vez bajo un modelo
multiinquilino, asignando y reasignando capacidad física y virtual de forma dinámica según la
demanda. Normalmente el cliente no necesita saber en qué servidor físico exacto corre su máquina,
aunque puede elegir un nivel superior de ubicación como una región o una zona de disponibilidad. En
OpenStack, Nova, Placement, Neutron y Cinder administran esos fondos comunes de CPU, memoria, red y
discos.

**Elasticidad rápida (*rapid elasticity*).** Los recursos pueden solicitarse y liberarse con
rapidez —incluso de forma automática— para crecer cuando sube la carga y reducirse cuando baja.
Desde la perspectiva del usuario, la capacidad disponible parece casi inmediata dentro de sus
cuotas asignadas. En un laboratorio pequeño la capacidad física es limitada, pero el mecanismo de
crear y destruir recursos al vuelo reproduce exactamente este principio.

**Servicio medido (*measured service*).** La plataforma controla y cuantifica el uso de recursos
(núcleos, gigabytes de memoria, gigabytes de disco, direcciones IP, ancho de banda) para ofrecer
transparencia tanto al proveedor como al consumidor, ya sea con fines de facturación interna,
control de costes o aplicación de cuotas. En OpenStack las cuotas por proyecto limitan el consumo y
los servicios de telemetría (tratados fuera del nivel COA) permiten medirlo a lo largo del tiempo.

### Los tres modelos de servicio: IaaS, PaaS y SaaS

El NIST SP 800-145 clasifica los servicios en la nube según el grado de control que conserva el
cliente frente a las capas que delega en el proveedor.

#### Infraestructura como servicio (IaaS)

En el modelo **IaaS** (*Infrastructure as a Service*), el proveedor entrega recursos informáticos
fundamentales —capacidad de cómputo virtual o física, almacenamiento en red y componentes básicos
de conectividad— sobre los que el cliente puede instalar y ejecutar cualquier software arbitrario,
incluidos sistemas operativos completos y aplicaciones propias (fuente: NIST SP 800-145, 2026-12-22).
El cliente no toca el hardware físico, el cableado del centro de datos ni el hipervisor subyacente,
pero sí tiene pleno control sobre el sistema operativo invitado, sus parches de seguridad, los
servicios que instala dentro y las reglas de red virtuales de sus máquinas.

Imagina que alquilas un **local comercial vacío** dentro de un edificio moderno. El propietario del
edificio mantiene la estructura, el tejado, la acometida eléctrica, el agua y la seguridad de la
entrada (eso es la infraestructura física y el hipervisor). Tú decides cómo pintar las paredes, qué
mobiliario instalar, a quién contratas y qué negocio montas dentro (eso son tu sistema operativo,
tu *middleware* y tus aplicaciones). Si se rompe una tubería del edificio responde el propietario;
si dejas la puerta de tu local abierta o no mantienes tus estanterías, la responsabilidad es tuya.
Ejemplos reales de IaaS son **OpenStack** y los servicios equivalentes de servidores virtuales en
nubes públicas; un **contraejemplo** es un correo web corporativo, donde jamás ves ni administras
un sistema operativo. En OpenStack, cada instancia de Nova, volumen de Cinder y red de Neutron
pertenece a esta capa. El **error frecuente** de quien llega a IaaS es suponer que, por estar «en
la nube», el proveedor actualizará automáticamente el sistema operativo Linux o las bases de datos
que corren dentro de sus instancias.

#### Plataforma como servicio (PaaS)

En el modelo **PaaS** (*Platform as a Service*), el proveedor suministra un entorno completo de
despliegue y ejecución listo para que el cliente suba y ejecute sus propias aplicaciones escritas
en lenguajes, bibliotecas y herramientas soportadas por la plataforma (fuente: NIST SP 800-145,
2026-12-22). El cliente se libera por completo de administrar servidores, almacenamiento base,
sistemas operativos, parches del kernel y configuraciones del servidor web o del entorno de
ejecución (*runtime*); su trabajo se concentra en el código fuente, los datos y determinados ajustes
de configuración de la aplicación.

Siguiendo la misma analogía, PaaS equivale a alquilar una **cocina industrial ya equipada y con
permisos al día**. No compras hornos, no reparas la extracción de humos ni limpias las calderas del
edificio: entras con tus ingredientes y tus recetas (tu código y tus datos) y empiezas a cocinar de
inmediato, aceptando a cambio las reglas y el equipamiento estándar que ofrece esa cocina. Ejemplos
reales son las plataformas gestionadas de despliegue de aplicaciones web o las bases de datos
completamente gestionadas donde solo administras esquemas y consultas; un **contraejemplo** es una
máquina virtual vacía de Nova en la que tienes que instalar tú mismo Linux, Python, Nginx y las
actualizaciones de seguridad. OpenStack **no es un PaaS por sí mismo**, aunque muchas organizaciones
despliegan plataformas PaaS o clústeres de aplicaciones *encima* de OpenStack. El **error
frecuente** es confundir una plantilla de máquina virtual con un PaaS: si puedes entrar por SSH
como `root` y eres responsable de ejecutar `apt upgrade`, sigues estando en IaaS.

#### Software como servicio (SaaS)

En el modelo **SaaS** (*Software as a Service*), el proveedor ofrece aplicaciones terminadas que se
ejecutan sobre infraestructura en la nube y a las que el usuario final accede mediante un navegador
web, una aplicación móvil o una interfaz programática ligera (fuente: NIST SP 800-145, 2026-12-22).
El cliente no gestiona redes, servidores, sistemas operativos, almacenamiento ni el código de la
aplicación; únicamente gestiona sus cuentas de usuario, los permisos internos que expone la
herramienta y los datos que introduce en ella.

La analogía cotidiana es **cenar en un restaurante**. No alquilas local ni cocinas ni friegas: te
sientas a la mesa, eliges platos de la carta (opciones de configuración disponibles) y disfrutas
del servicio. Si quieres cambiar cómo está diseñada la cocina o usar un ingrediente fuera de carta,
no tienes control para hacerlo. Ejemplos reales son los servicios de correo electrónico en la nube,
las suites ofimáticas en el navegador o los sistemas de gestión de clientes (*CRM*) por
suscripción; un **contraejemplo** es instalar tú mismo un servidor de correo en una instancia de
OpenStack, porque ahí cargas con el sistema operativo y el mantenimiento del software. En OpenStack
no se ofrece SaaS al usuario final —aunque el panel web Horizon se use desde el navegador, Horizon
es simplemente la consola de administración de un servicio IaaS—. El **error frecuente** consiste en
creer que cualquier herramienta accesible por navegador es SaaS: un panel web que sirve para crear
máquinas virtuales sigue formando parte de una plataforma IaaS.

#### Tabla de responsabilidades por capas

Esta tabla resume quién administra cada capa técnica desde un centro de datos tradicional propio
(*on-premise*) hasta SaaS:

| Capa técnica | Local (*on-premise*) | IaaS (p. ej. OpenStack) | PaaS | SaaS |
|---|---|---|---|---|
| **Aplicaciones** | Cliente | Cliente | Cliente | Proveedor |
| **Datos** | Cliente | Cliente | Cliente | Cliente (contenido y permisos) / Proveedor (plataforma) |
| **Entorno de ejecución (*runtime*)** | Cliente | Cliente | Proveedor | Proveedor |
| ***Middleware*** | Cliente | Cliente | Proveedor | Proveedor |
| **Sistema operativo** | Cliente | Cliente | Proveedor | Proveedor |
| **Virtualización** | Cliente | Proveedor | Proveedor | Proveedor |
| **Servidores físicos** | Cliente | Proveedor | Proveedor | Proveedor |
| **Almacenamiento físico** | Cliente | Proveedor | Proveedor | Proveedor |
| **Red física** | Cliente | Proveedor | Proveedor | Proveedor |

#### Dónde encajan CaaS y FaaS

Entre las tres categorías clásicas del NIST han surgido dos modelos intermedios muy extendidos.
**CaaS** (*Containers as a Service*, contenedores como servicio) se sitúa entre IaaS y PaaS: el
proveedor administra la infraestructura y el orquestador de contenedores (como Kubernetes),
mientras el cliente empaqueta sus aplicaciones en imágenes de contenedor y define cómo se escalan y
comunican; en el ecosistema OpenStack existen proyectos opcionales como Magnum o Zun para esta capa
(fuera del examen COA). **FaaS** (*Functions as a Service*, funciones como servicio o computación
sin servidor) se sitúa entre PaaS y SaaS: el cliente escribe únicamente funciones pequeñas que se
ejecutan en respuesta a eventos (como una petición HTTP o la subida de un archivo) y ni siquiera
gestiona procesos residentes ni escalado manual.

### Por qué OpenStack es IaaS y qué significa operarlo

OpenStack es una plataforma **IaaS** de código abierto porque entrega a sus usuarios bloques básicos
de infraestructura virtualizada bajo demanda: instancias de cómputo (Nova), discos de bloque
persistentes (Cinder), almacenamiento de objetos (Swift), redes y cortafuegos virtuales (Neutron),
catálogo de imágenes (Glance) e identidad (Keystone). OpenStack **sí** gestiona los fondos comunes
de recursos físicos, la ubicación de las máquinas virtuales, el aislamiento de red entre proyectos
y los límites de cuotas; OpenStack **no** gestiona tus aplicaciones web, tus copias de bases de
datos internas ni las vulnerabilidades dentro del sistema operativo de cada instancia.

Este matiz cambia por completo tu mentalidad cuando estudias para el examen COA. Cuando consumes
una nube pública eres el **cliente** del IaaS. Cuando administras OpenStack **tú eres el proveedor
del IaaS**: tu trabajo consiste en mantener sanos los servicios de infraestructura, organizar
dominios, proyectos y cuotas, publicar imágenes base, proporcionar redes externas y garantizar que
los usuarios y equipos de tu organización —que son tus **clientes internos**— puedan operar de
forma autónoma sin pisarse unos a otros.

### Los cuatro modelos de despliegue

El NIST SP 800-145 distingue cuatro formas de organizar y ofrecer una nube según quién la utiliza y
quién la controla (consultado el 2026-12-22):

- **Nube privada (*private cloud*):** infraestructura aprovisionada para el uso exclusivo de una
  sola organización (con múltiples departamentos o proyectos internos). Puede residir en las
  propias instalaciones de la organización o en un centro de datos de terceros, y operarla el
  equipo interno o un tercero. Es el caso de uso más habitual de OpenStack en empresas, operadores
  de telecomunicaciones y universidades, y es exactamente lo que construye nuestro laboratorio.
- **Nube comunitaria (*community cloud*):** infraestructura compartida por un grupo concreto de
  organizaciones con objetivos, normativas o requisitos de seguridad comunes —por ejemplo, un
  consorcio de centros de investigación científica que comparten una gran nube OpenStack—.
- **Nube pública (*public cloud*):** infraestructura abierta al público general u organizaciones
  independientes, operada por un proveedor comercial en sus propios centros de datos, con pago por
  uso y alto grado de multiinquilinato. Existen proveedores públicos construidos sobre OpenStack,
  además de los grandes proveedores comerciales.
- **Nube híbrida (*hybrid cloud*):** composición de dos o más nubes distintas (por ejemplo, una
  nube privada OpenStack y una nube pública) que siguen siendo entidades independientes pero están
  interconectadas mediante tecnología estándar o propietaria para mover datos o absorber picos de
  carga. Un **contraejemplo** es tener dos servidores aislados sin conectividad ni portabilidad
  entre sí: eso no es una nube híbrida, sino dos entornos separados.

### Modelo de responsabilidad compartida y multiinquilinato

El **modelo de responsabilidad compartida** establece una frontera clara: el proveedor de la nube
responde por la seguridad **de** la nube (servidores físicos, hipervisor, servicios de control,
aislamiento entre proyectos), mientras que el cliente responde por la seguridad **en** la nube
(contraseñas de sus usuarios, reglas de sus grupos de seguridad, cifrado de sus datos y parches del
sistema operativo de sus instancias). Piensa en un banco con cajas de seguridad: el banco garantiza
la cámara acorazada y las cerraduras (seguridad de la infraestructura), pero si tú prestas tu llave
o dejas tu caja abierta, el fallo es tuyo.

El **multiinquilinato (*multi-tenancy*)** es la arquitectura que permite que múltiples clientes,
departamentos o equipos independientes (inquilinos o *tenants*) compartan el mismo hardware físico
y los mismos servicios de control con aislamiento lógico de recursos, redes y permisos. Como un
bloque de viviendas que comparte cimientos, tuberías y ascensor, pero donde cada vecino tiene su
propia cerradura y su propio contador. En OpenStack cada inquilino se representa mediante un
**proyecto** (y grupos de proyectos mediante **dominios**) en Keystone: un usuario del proyecto A
no puede ver ni borrar las instancias ni los volúmenes del proyecto B, y las redes privadas de
ambos pueden usar incluso el mismo rango `10.0.0.0/24` sin colisionar gracias al aislamiento de
Neutron. El **error frecuente** consiste en asignar el rol `admin` a usuarios normales para «evitar
errores de permisos», rompiendo de golpe el aislamiento multiinquilino.

```text
          ┌─────────────────────────────────────────────────────┐
          │         Mismo hardware físico y controladores       │
          ├──────────────────────────┬──────────────────────────┤
          │  Proyecto A (Inquilino 1)│  Proyecto B (Inquilino 2)│
          │  Red privada 10.0.0.0/24 │  Red privada 10.0.0.0/24 │
          │  Instancias · Volúmenes  │  Instancias · Volúmenes  │
          │  Cuotas y roles propios  │  Cuotas y roles propios  │
          └──────────────────────────┴──────────────────────────┘
                 Aislamiento lógico gestionado por Keystone y Neutron
```

### Plano de control frente a plano de datos

En cualquier arquitectura de redes o nube conviene separar dos ámbitos con funciones muy distintas.
El **plano de control (*control plane*)** agrupa los servicios que reciben órdenes, autentican
usuarios, deciden dónde ubicar los recursos y guardan el estado deseado del sistema. El **plano de
datos (*data plane*)** agrupa los componentes que ejecutan el trabajo real de las cargas de los
usuarios: el procesador que corre las instancias, el tráfico de red que entra y sale de ellas y las
lecturas y escrituras sobre los discos.

La analogía más clara es un **aeropuerto**. La torre de control y los mostradores de facturación
son el plano de control: organizan quién embarca, asignan puertas y autorizan despegues. Las pistas
y los aviones volando son el plano de datos: transportan físicamente a los pasajeros. Si la torre de
control sufre una avería temporal, no se pueden despachar vuelos nuevos, pero los aviones que ya
están en el aire siguen volando. En OpenStack el plano de control vive en el nodo controlador
(Keystone, Nova API, `nova-scheduler`, Neutron Server, Glance API, Cinder API, Horizon, MariaDB,
RabbitMQ y Placement), mientras el plano de datos corre en los nodos de cómputo y almacenamiento
(procesos QEMU/KVM, flujos de Open vSwitch y volúmenes LVM expuestos por iSCSI). Un **contraejemplo**
de operación del plano de datos es ejecutar `openstack server list`: esa consulta solo interroga a
la base de datos del plano de control. El **error frecuente** es creer que si cae Horizon o `nova-api`
todas las máquinas virtuales en ejecución se apagan de inmediato; en realidad las instancias suelen
seguir funcionando en sus nodos de cómputo, aunque no puedas crear, modificar ni consultar recursos
hasta recuperar el control.

```text
  PLANO DE CONTROL (decisiones y gestión)
  Usuario → Horizon / CLI → Keystone / Nova API / Scheduler / Neutron Server / MariaDB
                                          │ órdenes de creación o cambio
                                          ▼
  PLANO DE DATOS (ejecución real de cargas)
  Procesos QEMU/KVM (instancias) ◄──► Tráfico OVS/VXLAN ◄──► Discos LVM/Cinder
```

### Elasticidad frente a escalabilidad

Aunque suelen usarse como sinónimos, describen propiedades distintas. La **escalabilidad
(*scalability*)** es la capacidad arquitectónica de un sistema para soportar un crecimiento
sostenido de carga añadiendo recursos, ya sea ampliando un mismo servidor con más CPU y RAM
(**escalado vertical** o *scale up*) o añadiendo más servidores en paralelo (**escalado horizontal**
o *scale out*). La **elasticidad (*elasticity*)** es la capacidad operativa de ajustar los recursos
**hacia arriba y también hacia abajo** con rapidez y de forma automática o semiautomática para
acompañar picos temporales de demanda y devolver la capacidad cuando el pico termina (fuente: NIST
SP 800-145, 2026-12-22).

Piensa en una cafetería. Reformar el local para pasar de diez mesas a cincuenta porque el barrio ha
crecido es **escalabilidad** (crecimiento planificado a medio plazo). Tener mesas plegables en el
almacén y personal de refuerzo que se activa el sábado por la mañana y se retira el lunes cuando el
local está vacío es **elasticidad** (adaptación rápida en ambos sentidos). Un servidor único al que
solo puedes ampliar RAM apagándolo es escalable verticalmente, pero **contraejemplo** de elasticidad
rápida. En OpenStack el diseño sin estado de muchas API permite escalar horizontalmente el plano de
control añadiendo nodos, mientras que los usuarios consiguen elasticidad lanzando y destruyendo
instancias a través de la API (o automatizándolo con orquestación como Heat en niveles superiores).
El **error frecuente** es diseñar para crecer pero olvidar liberar recursos al bajar la carga: un
sistema que solo crece nunca es elástico, solo caro.

### Mascotas frente a ganado

Esta metáfora clásica de operaciones en la nube distingue dos filosofías para administrar
servidores. Una **mascota (*pet*)** es un servidor único, con nombre propio, configurado a mano paso
a paso durante meses y prácticamente irrepetible; si enferma, el equipo dedica horas a curarlo para
no perder su configuración. El **ganado (*cattle*)** son servidores casi idénticos, generados de
forma automatizada a partir de una imagen base y una receta declarativa; si uno falla, no se repara
a mano, sino que se destruye y se reemplaza por uno nuevo en minutos.

Es la diferencia entre cuidar un vehículo clásico hecho a medida frente a operar una flota de
furgonetas de reparto intercambiables: cuando una furgoneta se avería, pasas la carga a otra igual
para no detener el servicio. En una nube IaaS como OpenStack, el cliente decide si trata sus
instancias como mascotas o como ganado, pero la arquitectura cloud está pensada para favorecer el
segundo enfoque: imágenes limpias en Glance, configuración automática al primer arranque con
`cloud-init`, estado persistente separado en volúmenes de Cinder o bases de datos dedicadas y
despliegue reproducible del propio OpenStack con Kolla-Ansible. Un **contraejemplo** de ganado es
una instancia única donde alguien instaló paquetes a mano por SSH sin documentarlos ni respaldar los
datos fuera del disco efímero. El **error frecuente** de los administradores recién llegados a
OpenStack es tratar de reparar manualmente el interior de una instancia efímera rota en lugar de
recrearla limpiamente desde su imagen y adjuntar de nuevo el volumen de datos.

### Comprueba lo aprendido (A.1)

*(Responde sin mirar el solucionario; comprueba después tus respuestas en
[m0-m1-solucionario.md](../../exams/cuestionarios/m0-m1-solucionario.md).)*

1. Una empresa virtualiza treinta servidores físicos, pero cada vez que un equipo necesita una
   máquina virtual debe abrir una solicitud que un técnico resuelve a mano en cuarenta y ocho horas.
   Según el NIST SP 800-145, ¿qué característica esencial falla y por qué no es todavía una nube?
2. Explica la diferencia entre administrar una aplicación sobre IaaS frente a PaaS, e indica qué
   cambia en tu papel cuando pasas de consumir una nube pública a administrar OpenStack.
3. Si el servicio `nova-api` se detiene en el controlador, ¿qué sucede con las instancias que ya
   están ejecutándose en el nodo de cómputo y qué sucede si un usuario intenta lanzar una nueva?
   Justifícalo usando los conceptos de plano de control y plano de datos.

---

## A.2 Virtualización, contenedores y hardware directo

### Virtualización frente a contenedores frente a hardware directo (*bare metal*)

Existen tres formas principales de ejecutar cargas de trabajo sobre un servidor físico, y
comprender dónde se traza la frontera de aislamiento en cada una evita la mayoría de las
confusiones en OpenStack.

En el despliegue sobre **hardware directo (*bare metal*)**, un único sistema operativo se instala
directamente sobre el servidor físico y controla sin intermediarios toda la CPU, la memoria, los
discos y las tarjetas de red. En la **virtualización**, un **hipervisor** divide el servidor
físico en múltiples **máquinas virtuales (VM)** aisladas; cada VM dispone de hardware virtualizado
propio y ejecuta su **propio kernel y sistema operativo completo** (puedes correr Linux y Windows a
la vez en la misma máquina física). En los **contenedores**, los procesos se ejecutan directamente
sobre el **mismo kernel del sistema operativo anfitrión**, pero aislados mediante mecanismos del
kernel de Linux (*namespaces* para aislar procesos, red y sistema de archivos, y *cgroups* para
limitar CPU y memoria).

Piensa en cómo alojar a varias familias. El **hardware directo** es una casa unifamiliar: toda la
parcela y las instalaciones son para un solo ocupante, con máximo rendimiento y privacidad, pero sin
compartir gastos ni reasignar habitaciones con rapidez. La **virtualización** es una urbanización
de chalés adosados sobre un terreno común: cada vivienda tiene su propia caldera y fontanería
(su propio kernel), así que un problema grave en una no tumba a la vecina. Los **contenedores**
son apartamentos dentro de un mismo edificio que comparten calefacción central y estructura (un
único kernel anfitrión): ocupan menos espacio, se abren en segundos y permiten mayor densidad, pero
dependen de la seguridad y salud del kernel compartido.

```text
   HARDWARE DIRECTO             VIRTUALIZACIÓN (VMs)               CONTENEDORES
  ┌──────────────────┐      ┌──────────┐  ┌──────────┐      ┌──────────┐  ┌──────────┐
  │   Aplicaciones   │      │  App A   │  │  App B   │      │  App A   │  │  App B   │
  ├──────────────────┤      ├──────────┤  ├──────────┤      ├──────────┤  ├──────────┤
  │  Bibliotecas/SO  │      │ SO Inv.A │  │ SO Inv.B │      │ Bin/Libs │  │ Bin/Libs │
  ├──────────────────┤      │ (Kernel) │  │ (Kernel) │      ├──────────┴──────────┤
  │  Kernel del SO   │      ├──────────┴──────────┤      │ Motor (Docker/Podman) │
  ├──────────────────┤      │ Hipervisor (KVM/QEMU)│      ├───────────────────────┤
  │ Hardware físico  │      ├──────────────────────┤      │  Kernel Linux único   │
  └──────────────────┘      │   Hardware físico    │      ├───────────────────────┤
                            └──────────────────────┘      │    Hardware físico    │
                                                          └───────────────────────┘
```

| Criterio | Hardware directo (*bare metal*) | Máquina virtual (KVM) | Contenedor (Docker/Podman) |
|---|---|---|---|
| Kernel | Único por servidor físico | Propio en cada VM | Compartido con el host Linux |
| Aislamiento | Físico total | Fuerte (asistido por hardware VT-x/AMD-V) | Lógico a nivel de procesos del kernel |
| Arranque habitual | Minutos | Decenas de segundos | Milisegundos o pocos segundos |
| Mezcla de sistemas operativos | Solo uno por servidor | Sí (Linux, Windows, BSD) | Solo compatibles con el kernel anfitrión |
| Uso principal en este curso | Nodos físicos del Perfil C (y proyecto Ironic fuera de COA) | Instancias lanzadas por Nova | Servicios internos de OpenStack desplegados por Kolla-Ansible |

En OpenStack conviven los tres mundos: **Kolla-Ansible** despliega los servicios de OpenStack
(`keystone`, `nova_api`, `neutron_server`, `nova_libvirt`) dentro de **contenedores** sobre el host
Linux; **Nova** aprovisiona **máquinas virtuales** para los usuarios usando KVM; y en grandes
despliegues, el proyecto **Ironic** (fuera del COA) gestiona servidores en **hardware directo**. Un
**contraejemplo** de contenedor es una instancia Windows ejecutándose dentro de un host Linux:
requiere un hipervisor y una máquina virtual completa. El **error frecuente** consiste en definir
un contenedor como «una máquina virtual pequeñita»: un contenedor **no** virtualiza hardware ni
arranca un kernel independiente.

### Hipervisor: tipos 1 y 2, y virtualización anidada

Un **hipervisor** (o monitor de máquinas virtuales, *VMM*) es la capa de software y firmware que
crea, ejecuta y aísla máquinas virtuales repartiendo los recursos de un servidor físico. Su
analogía cotidiana es la dirección de un centro de negocios que divide una planta diáfana en
despachos cerrados, garantizando que cada empresa reciba la electricidad y la conexión contratadas
sin ver los papeles de las demás. El proveedor del IaaS (administrador de OpenStack) gestiona el
hipervisor, mientras que el cliente gestiona únicamente lo que ocurre dentro de su máquina virtual.

Tradicionalmente se clasifican en dos tipos:

| Tipo | Cómo opera | Ejemplos reales | Rendimiento |
|---|---|---|---|
| **Tipo 1** (*bare metal*) | Opera directamente sobre el hardware físico sin un sistema operativo intermedio ajeno a la virtualización | **KVM** (integrado en el kernel Linux), VMware ESXi, Xen, Hyper-V (en su arquitectura de hipervisor) | Muy cercano al nativo; es el estándar de OpenStack |
| **Tipo 2** (*hosted*) | Se ejecuta como una aplicación más encima de un sistema operativo anfitrión convencional | VirtualBox, VMware Workstation, QEMU sin aceleración KVM | Menor, por la sobrecarga de atravesar otra capa |

Un **contraejemplo** de hipervisor es Docker: Docker orquesta contenedores usando características
del kernel Linux, pero no virtualiza CPU ni ejecuta kernels invitados. El **error frecuente** es
pensar que **Nova** es el hipervisor: Nova **no** virtualiza nada por sí mismo; es un orquestador
que delega la ejecución de cada máquina virtual en un hipervisor real mediante un controlador
(*driver*), normalmente `libvirt` sobre KVM/QEMU.

> **Matiz técnico sobre Hyper-V y virtualización anidada.** Microsoft diseña Hyper-V como un
> hipervisor tipo 1 en el que Windows corre como partición padre (*root partition*). Cuando usas
> Hyper-V para el laboratorio virtual (Perfiles A y B), necesitas **virtualización anidada** para
> ejecutar KVM dentro de una máquina virtual Linux. Según la documentación oficial de Microsoft
> (consultada el 2026-12-22), habilitar virtualización anidada requiere:
> - Con procesador **AMD:** host Windows 11 o Windows Server 2022 o superior y versión de
>   configuración de VM **9.3 o superior**.
> - Con procesador **Intel:** host Windows 10 o Windows Server 2016 o superior y versión de
>   configuración **8.0 o superior**.
> - **Restricción de soporte:** Microsoft documenta la anidación únicamente con Hyper-V como
>   hipervisor invitado e indica expresamente que **otros hipervisores (como KVM) dentro de una VM
>   Hyper-V no están soportados oficialmente**. Aunque en la práctica suele funcionar, siempre
>   debes demostrar con pruebas que `/dev/kvm` existe dentro de la VM y que Nova emplea
>   `virt_type=kvm` (laboratorio M2-1-01 en [M2-1 · Host Hyper-V](../02-laboratorio/m2-1-host-hyperv.md)).

### KVM, QEMU y libvirt

En el mundo Linux estos tres nombres aparecen siempre juntos, pero cumplen papeles distintos y
complementarios (fuente: documentación de KVM en el kernel Linux,
<https://docs.kernel.org/virt/kvm/index.html>, consultada el 2026-12-22):

- **KVM (*Kernel-based Virtual Machine*):** módulo del kernel de Linux (`kvm`, junto con `kvm_intel`
  o `kvm_amd`) que convierte al propio kernel en un hipervisor tipo 1 y expone el dispositivo
  `/dev/kvm`. Aprovecha las extensiones de virtualización por hardware **Intel VT-x** (`vmx`) o
  **AMD-V** (`svm`) para ejecutar las instrucciones de la máquina virtual directamente en el
  procesador físico. Cada VM aparece en el host como un proceso normal de Linux.
- **QEMU (*Quick Emulator*):** proceso en espacio de usuario que emula los dispositivos de la
  máquina virtual (placa base, tarjetas de red, controladores de disco, reloj, consola) y ejecuta
  la VM. Puede funcionar en dos modos radicalmente distintos: **con KVM** (usa `/dev/kvm`,
  rendimiento cercano al nativo) o **sin KVM / modo TCG** (*Tiny Code Generator*, traducción
  binaria por software de cada instrucción, órdenes de magnitud más lento y poco práctico para el
  laboratorio).
- **libvirt:** capa uniforme de gestión que ofrece una API estándar, un demonio (`libvirtd`), una
  descripción declarativa en XML de cada máquina virtual y una herramienta de consola (`virsh`).
  Gracias a libvirt, Nova puede crear, pausar, inspeccionar o destruir dominios QEMU/KVM sin
  construir manualmente comandos gigantes de QEMU.

```text
Usuario (CLI u Horizon)
   │  petición HTTP / API REST
   ▼
Nova API  ──►  Nova Scheduler (+ Placement)  ──►  Nova Compute (en el nodo de cómputo)
                                                         │  API libvirt
                                                         ▼
                                                      libvirtd  (en Kolla: contenedor nova_libvirt)
                                                         │  lanza y supervisa el proceso
                                                         ▼
                                                      QEMU/KVM  ──►  Máquina virtual invitada
```

| Componente | Analogía del transporte | Función técnica real |
|---|---|---|
| **KVM** | El motor | Convierte el kernel Linux en hipervisor y da acceso directo a VT-x/AMD-V (`/dev/kvm`) |
| **QEMU** | El chasis y el equipamiento | Emula discos, redes y dispositivos, y ejecuta el proceso de la VM |
| **libvirt** | El volante y el cuadro de mandos | Expone la API y `virsh` para gestionar ciclos de vida y configuraciones XML |
| **Nova** | El gestor de la flota | Decide cuándo y en qué nodo crear o mover una instancia |

> **Nota sobre despliegues en contenedores (Kolla-Ansible):** en un nodo de cómputo desplegado con
> Kolla-Ansible, `libvirtd` corre **dentro del contenedor `nova_libvirt`**, no instalado en el host.
> Instalar `libvirtd` directamente en el sistema anfitrión de un nodo de cómputo entra en conflicto
> con el contenedor. En esos nodos solo compruebas VT-x/AMD-V, `/dev/kvm` y los módulos `kvm*`.

### Virtualización de CPU y memoria

Cuando virtualizas recursos sobre un host necesitas dominar cuatro conceptos prácticos:

- **Sobrecompromiso (*overcommit*) de CPU:** consiste en asignar en conjunto más vCPU a las
  instancias que núcleos físicos tiene el nodo (por ejemplo, una relación 3:1 o 4:1). Es una
  práctica estándar porque rara vez todas las máquinas virtuales consumen el 100 % de CPU en el
  mismo milisegundo y el planificador del kernel reparte el tiempo de procesador.
- **NUMA (*Non-Uniform Memory Access*):** en servidores físicos con varios sockets o dominios de
  memoria, acceder a la memoria conectada al mismo procesador es más rápido que cruzar a otro
  socket. Puedes inspeccionar la topología real de cualquier nodo con `lscpu`.
- **Fijación (*pinning*) y páginas enormes (*hugepages*):** técnicas avanzadas para reservar núcleos
  físicos exclusivos o reducir el coste de traducción de direcciones de memoria en cargas críticas;
  quedan fuera del alcance del examen COA.
- **Memoria estática frente a reutilización (*balloon* / KSM):** por defecto las VMs reservan
  memoria de forma predecible. En entornos de laboratorio con virtualización anidada conviene usar
  **memoria estática** y aplicar siempre la regla genérica de **dejar RAM, CPU y disco libres para
  el sistema anfitrión**, porque agotar la memoria del host desencadena intercambio masivo (*swap*)
  y terminación brusca de procesos (*OOM killer*).

### Comprueba lo aprendido (A.2)

1. ¿Por qué es técnicamente incorrecto afirmar que un contenedor de Docker es simplemente «una
   máquina virtual ligera»? Menciona la diferencia clave en el kernel y pon un contraejemplo.
2. Si un administrador afirma «Nova usa KVM directamente para emular los discos y arrancar la
   máquina virtual», ¿qué imprecisiones contiene esa frase? Traza la cadena completa desde el
   usuario hasta el proceso QEMU/KVM.
3. ¿Qué diferencia real percibirás entre ejecutar QEMU con aceleración KVM frente a QEMU en modo
   TCG, y por qué es obligatorio comprobar `/dev/kvm` cuando usas Hyper-V como host de laboratorio?

---

## A.3 Máquina virtual, instancia, imagen y *flavor*

Quien empieza con OpenStack suele mezclar cuatro palabras que designan piezas distintas del mismo
puzle. Aclararlas desde el principio hace triviales los módulos de Nova (M5/M6) y Glance (M11).

Una **máquina virtual (VM)** es un ordenador simulado por software que ejecuta su propio sistema
operativo sobre un hipervisor. Una **instancia (*instance* o *server*)** es el nombre que recibe en
OpenStack una máquina virtual (o servidor aprovisionado) gestionada por **Nova** dentro de un
proyecto, junto con todos sus metadatos de nube: identificador UUID, proyecto propietario, puertos
de red en Neutron, pares de claves SSH y volúmenes adjuntos. Una **imagen (*image*)** es una
plantilla de disco inmutable —por ejemplo, una instalación limpia de Ubuntu Server o CirrOS en
formato `qcow2` o `raw`— almacenada en el catálogo de **Glance** que sirve como punto de partida
para arrancar instancias. Un ***flavor*** (perfil de tamaño) es una plantilla de recursos de
hardware virtual definida en **Nova** que especifica cuántas vCPU, cuánta RAM y cuánto espacio de
disco efímero (raíz, *ephemeral* y *swap*) recibirá la instancia.

La analogía cotidiana es el pedido de un **uniforme o traje a medida por catálogo**. La **imagen**
es el tejido y el diseño del traje (por ejemplo, Linux Ubuntu 24.04 o CirrOS). El ***flavor*** es la
talla (pequeña, mediana, grande: 1 vCPU y 512 MB de RAM frente a 4 vCPU y 8 GB de RAM). La
**instancia** es la prenda concreta ya fabricada y entregada a un cliente concreto con su etiqueta
de pedido. Nadie puede ponerse una talla («talla M») sin tejido, ni elegir tejido sin talla.

```text
   IMAGEN (Glance)                  FLAVOR (Nova)                 RED / CLAVE / SEGURIDAD
  ┌──────────────────┐            ┌──────────────────┐           ┌────────────────────────┐
  │ ubuntu-24.04     │            │ m1.small         │           │ red-proyecto, clave SSH│
  │ (disco base SO)  │     +      │ 1 vCPU · 2 GB RAM│     +     │ grupo de seguridad     │
  └────────┬─────────┘            │ 20 GB disco raíz │           └───────────┬────────────┘
           │                      └────────┬─────────┘                       │
           └───────────────────────────────┼─────────────────────────────────┘
                                           ▼
                         ┌───────────────────────────────────┐
                         │  INSTANCIA NOVA (UUID único)      │
                         │  Máquina virtual activa en KVM    │
                         └───────────────────────────────────┘
```

Respecto a **quién gestiona qué**: el administrador de OpenStack (proveedor del IaaS) suele definir
los *flavors* públicos y publicar las imágenes oficiales verificadas en Glance, mientras que los
usuarios de cada proyecto combinan un *flavor* y una imagen para lanzar sus instancias (y pueden
subir imágenes privadas propias si sus permisos lo permiten). Ejemplos reales son lanzar una
instancia con la imagen `cirros-0.6.2` y el *flavor* `m1.tiny` (1 vCPU, 512 MB RAM, 1 GB disco);
un **contraejemplo** es intentar «arrancar un *flavor*» sin imagen ni volumen de arranque, o creer
que editar un archivo dentro de una instancia modifica la imagen original de Glance (la imagen es
de solo lectura; cada instancia recibe su propia copia de disco). El **error frecuente** consiste en
confundir el **disco efímero del *flavor*** con almacenamiento persistente: cuando eliminas una
instancia que arrancó desde imagen sobre disco efímero, ese disco desaparece con ella.

### Comprueba lo aprendido (A.3)

1. Explica la relación entre imagen, *flavor* e instancia en OpenStack. Si modificas un archivo de
   configuración dentro de una instancia en ejecución, ¿se altera la imagen almacenada en Glance?
2. ¿Qué diferencia existe entre eliminar una instancia cuyo disco raíz es el disco efímero del
   *flavor* frente a una que guarda sus datos en un volumen de Cinder?

---

## A.4 Almacenamiento en la nube: bloques, objetos, ficheros y protección de datos

### Almacenamiento de bloques, de objetos y de ficheros

No todos los datos se guardan ni se consumen de la misma manera. En computación en la nube existen
tres modelos de almacenamiento con arquitecturas y casos de uso incompatibles entre sí:

- **Almacenamiento de bloques (*block storage*):** expone volúmenes crudos de tamaño fijo divididos
  en bloques, exactamente igual que un disco duro conectado por cable a un servidor. El sistema
  operativo de la instancia ve un dispositivo (por ejemplo `/dev/vdb`), lo particiona, crea un
  sistema de archivos (`ext4`, `xfs`) y lo monta. Ofrece baja latencia y acceso aleatorio rápido,
  pero por regla general un volumen se adjunta a una sola instancia a la vez (salvo sistemas de
  archivos en clúster especializados). En OpenStack lo proporciona **Cinder**.
- **Almacenamiento de objetos (*object storage*):** almacena ficheros completos como **objetos**
  autocontenidos (datos binarios + metadatos arbitrarios + identificador único) dentro de un espacio
  plano agrupado en **contenedores** (*buckets* o *containers*), sin jerarquía real de directorios
  ni permisos POSIX. Se accede únicamente mediante API HTTP/REST (`GET`, `PUT`, `DELETE`). Es
  masivamente escalable y duradero, ideal para imágenes, vídeos, archivos estáticos, registros y
  copias de seguridad. En OpenStack lo proporciona **Swift**.
- **Almacenamiento de ficheros (*file storage*):** ofrece un sistema de archivos compartido en red
  con carpetas jerárquicas y protocolos estándar como NFS o SMB/CIFS, de modo que muchas instancias
  pueden leer y escribir simultáneamente en el mismo directorio compartido. En OpenStack lo
  proporciona el servicio opcional **Manila** (fuera del alcance del COA).

La analogía cotidiana distingue los tres sin esfuerzo: el **almacenamiento de bloques** es un
**maletín con candado** que llevas contigo y organizas por dentro como quieras (solo lo abre quien
lo tiene conectado); el **almacenamiento de objetos** es una **consigna de estación** donde dejas
una maleta cerrada, recibes un número de resguardo y para cambiar algo dentro tienes que recogerla
y volver a depositar una nueva versión; el **almacenamiento de ficheros** es un **archivador común
de oficina** con carpetas etiquetadas al que accede todo el departamento a la vez. El proveedor
administra los discos físicos, LVM o el clúster subyacente; el cliente crea volúmenes, formatea su
sistema de archivos (en bloques) o gestiona contenedores y permisos de acceso (en objetos).

| Criterio | Bloques (Cinder) | Objetos (Swift) | Ficheros (Manila / NFS) |
|---|---|---|---|
| Interfaz de acceso | Dispositivo de bloque (`/dev/vdX`) | API HTTP/REST (`PUT`/`GET`) | Sistema de archivos en red (NFS/SMB) |
| Estructura | Bloques crudos (tú creas el sistema de archivos) | Plana: contenedor + clave + metadatos | Árbol jerárquico de directorios |
| Acceso simultáneo desde varias VMs | No por defecto | Sí (miles de clientes HTTP) | Sí (nativo) |
| Ejemplos reales | Bases de datos relacionales, disco del SO | Imágenes estáticas, copias de seguridad, archivos multimedia | Carpetas compartidas entre servidores web |
| Contraejemplo | Servir millones de fotos directamente a navegadores | Ejecutar una base de datos PostgreSQL directamente sobre Swift | Montar un disco crudo de arranque por protocolo HTTP |

El **error frecuente** es intentar usar almacenamiento de objetos como si fuera un disco duro
montable para bases de datos transaccionales, o crear volúmenes de bloque gigantes para almacenar
archivos estáticos compartidos que encajarían mucho mejor en Swift.

### Volúmenes, instantáneas (*snapshots*) y copias de seguridad (*backups*)

Dentro del almacenamiento de bloques (y de las instancias) hay tres conceptos que conviene
distinguir con absoluta precisión porque confundirlos provoca pérdidas reales de datos.

Un **volumen (*volume*)** es un disco virtual persistente gestionado por **Cinder** cuyo ciclo de
vida es independiente del de la instancia: puedes desconectarlo de una instancia, borrar esa
instancia y adjuntar el volumen a otra nueva sin perder un solo byte. Una **instantánea
(*snapshot*)** es una captura puntual del estado de un volumen (o del disco de una instancia) en un
instante dado, creada casi al momento mediante técnicas de escritura en copia (*copy-on-write*). En
backends como LVM o Ceph, una instantánea suele depender del volumen original y reside **en el
mismo sistema de almacenamiento**: sirve para volver atrás rápido antes de una actualización de
software o para clonar un volumen. Una **copia de seguridad (*backup*)** es una copia completa e
independiente de los datos del volumen que se exporta a un **repositorio separado** (por ejemplo,
almacenamiento de objetos como Swift o un servidor NFS externo), de manera que sobrevive incluso si
el disco o el nodo de Cinder donde vivía el volumen original se destruye físicamente.

La analogía cotidiana es un **cuaderno de apuntes**. El **volumen** es el cuaderno donde escribes
cada día. La **instantánea** es un marcapáginas con papel calco dentro del mismo cuaderno que te
permite saber cómo estaba la página el martes a las 10:00 y deshacer tachones recientes —pero si el
cuaderno se quema, pierdes también el marcapáginas—. La **copia de seguridad** es fotocopiar el
cuaderno completo y guardar las fotocopias en otra casa distinta.

```text
  Mismo nodo/backend Cinder (LVM)                       Repositorio independiente (p. ej. Swift)
  ┌─────────────────────────────────────────┐           ┌──────────────────────────────────────┐
  │  Volumen Cinder (datos activos)         │           │  Copia de seguridad (Backup)         │
  │     └── Instantánea (Snapshot)          │ ──copia──►│  Autocontenida y aislada del fallo   │
  │         (depende del mismo backend)     │  completa │  físico del backend original         │
  └─────────────────────────────────────────┘           └──────────────────────────────────────┘
```

| Propiedad | Volumen | Instantánea (*snapshot*) | Copia de seguridad (*backup*) |
|---|---|---|---|
| Independencia física del *backend* original | Vive en el *backend* | Depende del *backend* (y a menudo del volumen padre) | Independiente (otro almacén de respaldo) |
| Velocidad de creación | Rápida | Casi instantánea | Más lenta (transfiere datos al repositorio externo) |
| Ejemplo real de uso | Disco `/var/lib/postgresql` de una VM | Punto de retorno justo antes de actualizar un paquete crítico | Recuperación tras la rotura total del disco del nodo de almacenamiento |
| Contraejemplo | No es copia de seguridad | **No protege contra fallo físico del disco o del nodo** | No se monta directamente como disco activo sin restaurarla antes |

El **error frecuente** más grave en administración de sistemas es asumir que «ya tenemos
*snapshots*, así que tenemos copias de seguridad». En Cinder (M9), además, recuerda que no podrás
eliminar un volumen mientras tenga instantáneas dependientes en backends como LVM, y que adjuntar un
volumen en OpenStack solo presenta el dispositivo virtual al hipervisor: todavía debes formatearlo
y montarlo dentro del sistema operativo invitado.

### Tecnologías de almacenamiento presentes en el laboratorio

- **LVM (*Logical Volume Manager*):** capa de gestión de volúmenes de Linux que agrupa discos o
  particiones físicas (**PV**, *Physical Volumes*) en un fondo común llamado **grupo de volúmenes
  (VG)** y recorta desde ahí **volúmenes lógicos (LV)**. Kolla-Ansible con backend LVM utiliza un
  grupo de volúmenes llamado `cinder-volumes` para crear cada volumen de Cinder y sus instantáneas.
- **`qcow2` frente a `raw`:** `qcow2` (*QEMU Copy-On-Write v2*) es un formato de imagen de disco que
  ocupa solo el espacio escrito, soporta compresión e instantáneas; `raw` es un archivo plano sin
  cabecera ni sobrecarga de traducción, con mayor rendimiento directo pero mayor tamaño inicial.
- **Ceph RBD:** sistema de almacenamiento distribuido y replicado muy usado en OpenStack de
  producción; queda fuera del alcance del laboratorio COA inicial para mantener requisitos
  asequibles.

### Comprueba lo aprendido (A.4)

1. Un equipo quiere guardar diez millones de facturas en PDF a las que accederán aplicaciones web
   mediante URLs HTTP y, por otro lado, desplegar una base de datos transaccional que necesita un
   sistema de archivos `ext4` de baja latencia. ¿Qué servicio de OpenStack corresponde a cada caso
   y por qué?
2. Explica con tus palabras por qué una instantánea (*snapshot*) de Cinder sobre LVM no sustituye a
   una copia de seguridad (*backup*).
3. ¿Qué relación guardan los volúmenes físicos (PV), el grupo de volúmenes `cinder-volumes` (VG) y
   los volúmenes lógicos (LV) en un nodo de almacenamiento de nuestro laboratorio?

---

## A.5 Redes virtuales

En un centro de datos tradicional las máquinas se conectan con cables físicos a conmutadores y
enrutadores de hardware. En una nube IaaS como OpenStack hay decenas de proyectos independientes
creando y borrando redes cada minuto, por lo que toda la conectividad se define por software
mediante **redes virtuales** gestionadas por **Neutron**.

### Capa 2 (L2) y Capa 3 (L3)

El tráfico de red se organiza en capas (modelo OSI / TCP-IP), pero en OpenStack dominarás casi todo
si distingues con claridad las dos capas principales:

- **Capa 2 (enlace de datos, L2):** entrega tramas dentro de una **misma red local** usando
  direcciones físicas **MAC** a través de conmutadores (*switches*). Si dos instancias están en la
  misma subred virtual, hablan directamente en capa 2 sin pasar por ningún enrutador.
- **Capa 3 (red, L3):** encamina paquetes entre **redes distintas** usando direcciones **IP**,
  máscaras de subred y tablas de rutas en **enrutadores (*routers*)**. Para que una instancia en
  `10.0.1.0/24` alcance otra en `10.0.2.0/24` o salga a la red externa, necesita obligatoriamente un
  enrutador de capa 3.

La analogía cotidiana es el correo postal: la **capa 2** es repartir una nota entre despachos de
la **misma oficina** mirando el nombre en la puerta (dirección MAC); la **capa 3** es enviar una
carta a **otra ciudad** poniendo ciudad y código postal (dirección IP y subred) para que las
oficinas de correos (enrutadores) la reenvíen de salto en salto. El **error frecuente** es esperar
que dos instancias en subredes distintas se comuniquen solo por estar en el mismo servidor físico:
sin un enrutador de Neutron que una ambas subredes, no se verán.

### Puente Linux (*Linux bridge*) y Open vSwitch (OVS)

Cuando diez máquinas virtuales corren dentro del mismo nodo de cómputo, necesitan un conmutador
dentro del propio sistema operativo para conectarse entre sí y hacia la tarjeta física del nodo. Un
**puente Linux (*Linux bridge*)** es un conmutador Ethernet sencillo integrado en el kernel Linux.
**Open vSwitch (OVS)** es un conmutador virtual programable de nivel profesional que soporta
OpenFlow, túneles, calidad de servicio (QoS) y aislamiento avanzado. Como una regleta inteligente o
un conmutador físico de armario implementado por software dentro del servidor. En nuestro
laboratorio **2026.1 Gazpacho** usamos **ML2 con Open vSwitch**
(`neutron_plugin_agent: "openvswitch"`, ya que el mecanismo `linuxbridge` de Neutron fue retirado
en 2026.1), donde puentes como `br-int` (puente de integración de instancias), `br-tun` (túneles) y
`br-ex` (puente de red externa conectado a NIC2) articulan todo el tráfico. Un **contraejemplo** es
asignar una dirección IP directamente a la tarjeta física conectada a `br-ex`: rompe el puente
externo de Neutron.

### VLAN y VXLAN

Cuando múltiples proyectos comparten los mismos cables físicos entre nodos, hay que aislar el
tráfico de capa 2 de cada red virtual. Existen dos mecanismos principales:

- **VLAN (IEEE 802.1Q):** inserta una etiqueta numérica de 12 bits en la cabecera Ethernet para
  separar hasta 4094 redes lógicas sobre un mismo enlace físico. Es eficiente, pero exige que los
  conmutadores físicos intermedios estén configurados como puertos *trunk* y conozcan los rangos
  VLAN permitidos. Por eso en laboratorios con conmutadores sencillos no administrables no suele ser
  viable.
- **VXLAN (*Virtual Extensible LAN*):** encapsula la trama Ethernet completa de capa 2 **dentro de
  un paquete UDP/IP normal** para enviarla entre nodos de OpenStack a través de la red IP existente
  (un «túnel» o red superpuesta/*overlay*). Utiliza identificadores de 24 bits (más de 16 millones
  de redes virtuales) y permite que cualquier usuario cree redes autoservicio (*self-service*) sin
  que el administrador tenga que reconfigurar conmutadores físicos.

Piensa en **VLAN** como carriles pintados en una carretera física (el número de carriles está
limitado por la carretera y la dirección de tráfico tiene que pintarlos de antemano), y en **VXLAN**
como enviar cajas cerradas por una empresa de paquetería convencional: a la carretera solo le
importa la dirección de origen y destino de las furgonetas (las IP de los nodos físicos), sin
importarle qué dirección interna lleva cada sobre dentro de la caja.

```text
  Nodo de cómputo 1 (IP túnel: 172.16.10.12)       Nodo de cómputo 2 (IP túnel: 172.16.10.14)
  ┌──────────────────────────┐                     ┌──────────────────────────┐
  │ VM A (10.0.1.5)          │                     │ VM B (10.0.1.8)          │
  │   └─► OVS (br-int/br-tun)│──[Trama L2 dentro──►│ OVS (br-tun/br-int) ─►   │
  └──────────────────────────┘   de UDP/IP VXLAN]  └──────────────────────────┘
                         Red IP de gestión/túnel (NIC1)
```

El **error frecuente** en VXLAN es olvidar la sobrecarga de las cabeceras de encapsulado (50 bytes
adicionales): si la unidad máxima de transmisión (**MTU**) de la red virtual no se ajusta por
debajo de los 1500 bytes habituales (por ejemplo, a 1450 bytes), los paquetes pequeños como `ping`
funcionan pero las sesiones SSH o descargas HTTP se congelan.

### DHCP, NAT, direcciones IP flotantes y grupos de seguridad

Cuatro piezas completan el acceso diario a una instancia en Neutron:

- **DHCP (*Dynamic Host Configuration Protocol*):** protocolo que entrega automáticamente a cada
  instancia su dirección IP privada, máscara, puerta de enlace, DNS y rutas al arrancar. En
  OpenStack con ML2/OVS lo ejecuta el agente DHCP de Neutron en un espacio de nombres aislado.
- **NAT (*Network Address Translation*):** traducción de direcciones IP en un enrutador. Con
  **SNAT** (*Source NAT*), las instancias con IP privadas (`10.0.1.0/24`) pueden iniciar conexiones
  salientes hacia la red externa compartiendo la IP del enrutador. Con **DNAT** (*Destination NAT*),
  el tráfico entrante dirigido a una dirección externa se redirige hacia la IP privada interna de
  una instancia concreta.
- **Dirección IP flotante (*floating IP*):** es una dirección reservada de la red externa/proveedor
  que Neutron asocia dinámicamente mediante NAT 1:1 a un puerto privado de una instancia. El sistema
  operativo dentro de la instancia **no ve la IP flotante en `ip addr`**; solo ve su IP privada
  fija, mientras el enrutador de Neutron traduce el tráfico al vuelo. Como un número de teléfono
  público de centralita que desvía la llamada a una extensión interna: puedes reasignar el número
  público a otra extensión sin cambiar el teléfono interno.
- **Grupo de seguridad (*security group*):** cortafuegos virtual **con estado (*stateful*)**
  aplicado al puerto de cada instancia mediante reglas explícitas de entrada (*ingress*) y salida
  (*egress*). Por defecto en OpenStack bloquea todo el tráfico entrante no autorizado y permite el
  saliente; al ser con estado, si autorizas una petición entrante por el puerto TCP 22 (SSH), la
  respuesta saliente de esa misma conexión queda permitida automáticamente.

En cuanto a **quién gestiona qué**, el administrador crea la red externa física/plana (`provider`)
que conecta con el exterior, mientras los usuarios de cada proyecto crean sus redes privadas
autoservicio, sus subredes, sus enrutadores, solicitan IP flotantes del fondo común y definen las
reglas de sus grupos de seguridad. Un **contraejemplo** de regla de grupo de seguridad es intentar
crear una regla de denegación explícita (`DENY`) en Neutron clásico: los grupos de seguridad solo
declaran reglas de permiso (`ALLOW`); todo lo no permitido se descarta implícitamente. El **error
frecuente** es no poder acceder por SSH a una instancia recién creada y culpar a Nova cuando en
realidad falta abrir el puerto TCP 22 en el grupo de seguridad o asignar una IP flotante.

### Comprueba lo aprendido (A.5)

1. Explica la diferencia entre VLAN y VXLAN en OpenStack y justifica por qué VXLAN permite a los
   usuarios crear sus propias redes privadas sin tocar la configuración de los conmutadores físicos.
2. Si entras por consola en una instancia que tiene asignada una IP flotante y ejecutas `ip addr`,
   ¿aparecerá la IP flotante configurada en su interfaz de red? Explica por qué usando el concepto
   de NAT.
3. Creas una instancia con IP flotante en una red privada conectada a un enrutador hacia la red
   externa, pero `ping` y `ssh` fallan por tiempo de espera agotado. Menciona dos causas probables
   relacionadas con Neutron antes de sospechar del sistema operativo de la instancia.

---

## A.6 Organización, límites, interfaces y automatización

Antes de entrar en la arquitectura de OpenStack (M1), el despliegue con Kolla-Ansible (M2) y las
API y línea de comandos (M3), conviene dominar seis conceptos transversales.

### Región y zona de disponibilidad

Una **región (*region*)** en OpenStack es un despliegue completo e independiente de servicios de
infraestructura con su propio conjunto de endpoints en el catálogo de Keystone (por ejemplo,
`RegionOne` en Madrid y `RegionTwo` en Fráncfort). Las regiones suelen compartir autenticación de
Keystone pero **no** comparten redes de capa 2 ni almacenamiento local, aislando por completo
desastres geográficos. Una **zona de disponibilidad (*availability zone*, AZ)** es una agrupación
lógica de nodos físicos **dentro de una misma región** diseñada para separar dominios de fallo
(por ejemplo, distinta alimentación eléctrica o distinto armario *rack*), de modo que el usuario
pueda indicar dónde colocar sus instancias o volúmenes.

Piensa en una cadena hotelera: las **regiones** son hoteles en ciudades distintas; las **zonas de
disponibilidad** son edificios o alas independientes dentro del mismo complejo hotelero con cuadros
eléctricos separados. El administrador define regiones y zonas de disponibilidad (en Nova mediante
agregados de hosts y en Cinder mediante configuración de *backends*); el usuario elige la región y,
opcionalmente, la zona de disponibilidad al lanzar recursos. Un **contraejemplo** de alta
disponibilidad entre regiones es crear dos proyectos distintos dentro de la misma zona: comparten
exactamente el mismo hardware físico. El **error frecuente** consiste en confundir regiones con
zonas de disponibilidad y esperar que una instancia pueda migrar en vivo entre regiones distintas.

### Cuotas

Una **cuota (*quota*)** es un límite máximo configurable por proyecto (o por usuario) sobre la
cantidad de recursos que puede consumir en cada servicio: número de instancias, vCPU totales,
megabytes de RAM, número de volúmenes y gigabytes de almacenamiento en Cinder, o cantidad de redes,
enrutadores, puertos e IP flotantes en Neutron. Es exactamente el **presupuesto mensual asignado a
cada departamento** de una empresa: evita que un departamento gaste por error (o por un bucle
infinito en un script) todos los fondos comunes de la organización y deje sin recursos a los demás.

El administrador de la nube establece las cuotas predeterminadas y las ajusta por proyecto; el
usuario del proyecto puede consultar cuánto ha consumido y cuánto le queda disponible
(`openstack quota show`). Un **contraejemplo** de cuota es el límite físico real del hipervisor:
un proyecto puede tener una cuota de 100 vCPU, pero si en los nodos físicos solo quedan 4 vCPU
libres, el planificador rechazará la creación por falta de capacidad real, no por cuota. El **error
frecuente** ante un fallo de creación de instancias o volúmenes es buscar errores en el hipervisor
sin comprobar primero si el proyecto ha agotado su cuota.

### API REST, HTTP y JSON

Una **API REST** (*Representational State Transfer*) es un estilo de interfaz de programación que
expone los recursos de un servicio a través del protocolo **HTTP/HTTPS** mediante direcciones URL
únicas, verbos estándar y mensajes estructurados habitualmente en formato **JSON** (*JavaScript
Object Notation*, pares clave-valor legibles tanto por humanos como por programas). En REST, cada
verbo HTTP expresa una acción clara sobre un recurso: `GET` consulta, `POST` crea, `PUT` o `PATCH`
actualiza y `DELETE` elimina. El servidor responde con un **código de estado HTTP**: `2xx` indica
éxito (`200 OK`, `201 Created`, `202 Accepted`), `4xx` indica error del cliente (`401 Unauthorized`
por token inválido, `403 Forbidden` por falta de permisos, `404 Not Found` por recurso inexistente)
y `5xx` indica fallo interno del servidor (`500`, `503`).

La analogía cotidiana es el **servicio de mesa en un restaurante**: tú (el cliente) entregas un
pedido escrito en un formato acordado (JSON) al camarero (HTTP) diciendo qué acción quieres sobre
qué plato (verbo + URL), y la cocina (el servicio OpenStack) te devuelve el plato o una nota breve
explicando por qué no pudo prepararlo (código de estado).

En OpenStack **absolutamente todo pasa por API REST**: tanto el panel web Horizon como el cliente
`openstack` de línea de comandos son simples clientes HTTP que envían cabeceras como
`X-Auth-Token: <token>` y cuerpos JSON a Keystone, Nova, Neutron, Glance, Cinder y Swift. Por eso,
en M3 podrás añadir `--debug` a cualquier comando `openstack` para ver la petición HTTP exacta y la
respuesta JSON real:

```json
{
  "server": {
    "name": "web-01",
    "imageRef": "70a599e0-31e7-49b7-b260-868f441e862b",
    "flavorRef": "1",
    "networks": [{ "uuid": "a1b2c3d4-0000-4000-8000-111122223333" }]
  }
}
```

Un **contraejemplo** de API REST es conectarse por SSH al nodo controlador para editar tablas de
MariaDB directamente a mano: saltarse las API rompe la coherencia entre servicios. El **error
frecuente** es no distinguir `401 Unauthorized` (fallo de autenticación: credenciales o token
caducado) de `403 Forbidden` (estás autenticado, pero tu rol no tiene permiso para esa operación).

### Control de acceso basado en roles (RBAC)

El **control de acceso basado en roles (*Role-Based Access Control*, RBAC)** es un modelo de
autorización que asigna permisos a **roles** (funciones o perfiles) en lugar de asignarlos
individualmente persona por persona, y luego otorga esos roles a usuarios o grupos dentro de un
**alcance (*scope*)** concreto. Antes de aplicar RBAC ocurre la **autenticación** (comprobar quién
eres mediante contraseña o token); RBAC resuelve la **autorización** (comprobar qué puedes hacer).

Piensa en las tarjetas de acceso de un **hospital**. No se programa cada puerta una a una con el
nombre de cada empleado: existen perfiles como «visitante», «enfermería», «cirugía» y
«mantenimiento». Si un profesional cambia de departamento, basta con cambiarle el rol asignado en
ese ámbito. En OpenStack, **Keystone** define por defecto los roles **`admin`**, **`member`** y
**`reader`** (solo lectura), y cada servicio evalúa sus reglas de autorización mediante archivos de
política (`policy.yaml`) combinados con el alcance del token (proyecto, dominio o sistema). En **2026.1 Gazpacho**, Keystone, Nova, Neutron y Glance ya aplican por defecto las nuevas
políticas RBAC seguras (`enforce_new_defaults = True` y `enforce_scope = True`), mientras que
Cinder todavía las mantiene desactivadas por defecto (ver
[Requisitos y versiones](../00-requisitos-y-versiones.md#38-keystone-y-políticas-rbac-en-20261-gazpacho)).
Un **contraejemplo** de RBAC es compartir una única contraseña de `admin` entre todos los
desarrolladores del equipo. El **error frecuente** consiste en confundir autenticación con
autorización o asignar el rol `admin` a un usuario de proyecto que únicamente necesitaba `member`.

### Alta disponibilidad

La **alta disponibilidad (*high availability*, HA)** es la propiedad de una arquitectura diseñada
para continuar prestando servicio sin interrupciones apreciables incluso cuando falla un componente
individual (un servidor, un disco, una fuente de alimentación o un proceso). Se consigue eliminando
los **puntos únicos de fallo (*single points of failure*)** mediante redundancia activa o
activo-pasivo, balanceadores de carga con dirección IP virtual (VIP) y mecanismos de consenso o
**quórum** para componentes con estado (bases de datos y colas de mensajes).

La analogía cotidiana es el suministro eléctrico de un **quirófano**: no basta con un enchufe, se
cuenta con alimentación redundante y generadores de respaldo que entran automáticamente si cae la
red principal. En OpenStack, la alta disponibilidad del plano de control exige al menos **tres
nodos controladores** para mantener el quórum de MariaDB/Galera y RabbitMQ y evitar la división de
estado (*split-brain*). Un **contraejemplo** es hacer una copia de seguridad nocturna o añadir un
cuarto nodo como segundo cómputo: las copias protegen contra pérdida de datos (recuperación ante
desastres), no evitan la caída del servicio, y un único controlador adicional no forma quórum de
tres. El **error frecuente** consiste en afirmar que un despliegue con dos controladores ofrece
alta disponibilidad completa para bases de datos con quórum, cuando con dos nodos la pérdida de uno
deja sin mayoría al clúster.

### Contenedor e idempotencia

Al desplegar OpenStack con **Kolla-Ansible** (en M2) trabajarás constantemente con dos conceptos
técnicos que debes entender antes de ejecutar el primer comando:

- **Contenedor (*container*):** unidad ejecutable ligera que empaqueta un servicio junto con sus
  bibliotecas y dependencias a partir de una **imagen de contenedor** inmutable, ejecutándose como
  un proceso aislado sobre el kernel Linux del host (mediante *namespaces* y *cgroups*) bajo un
  motor como **Docker** o **Podman**. Piensa en un contenedor marítimo estandarizado: el barco
  (host) y la grúa (Docker/Podman) lo manipulan igual lleve lo que lleve dentro, y el contenido no
  se mezcla con la carga de los contenedores vecinos. En Kolla-Ansible cada componente de OpenStack
  (`keystone`, `nova_api`, `neutron_openvswitch_agent`, `nova_libvirt`) corre en su propio
  contenedor, lo que permite fijar versiones exactas (como Gazpacho 2026.1) sin contaminar el
  sistema operativo del nodo.
- **Idempotencia (*idempotency*):** propiedad de una operación o receta de automatización por la
  cual ejecutarla **una vez o diez veces seguidas produce exactamente el mismo estado final** sin
  duplicar recursos ni romper lo que ya estaba correcto. La analogía perfecta es un **termostato**
  fijado a 21 °C frente a un botón de «subir 2 °C»: pulsar «fijar a 21 °C» cinco veces seguidas deja
  la habitación exactamente a 21 °C (idempotente), mientras que pulsar cinco veces «subir 2 °C»
  acaba abrasando la habitación (no idempotente). **Ansible** y **Kolla-Ansible** están diseñados
  bajo este principio declarativo: si una tarea asegura que el paquete `docker` está instalado o
  que una línea concreta existe en `nova.conf`, volver a lanzar `kolla-ansible deploy` solo aplica
  los cambios pendientes.

Un **contraejemplo** de script idempotente es un comando `echo "172.16.10.11 controller01" >> /etc/hosts`
lanzado sin comprobar si la línea ya existe: cada ejecución añade un duplicado. El **error
frecuente** con contenedores es guardar datos o editar archivos dentro del contenedor efímero sin
montarlos en volúmenes persistentes ni reflejarlos en `globals.yml` o `/etc/kolla/config/`: al
recrear el contenedor en el siguiente despliegue, esos cambios manuales desaparecen.

### Comprueba lo aprendido (A.6)

1. Explica la diferencia entre una **región** y una **zona de disponibilidad** en OpenStack, y
   aclara por qué un error `401 Unauthorized` al llamar a una API REST no tiene la misma causa que
   un error `403 Forbidden`.
2. ¿Por qué un laboratorio con dos nodos controladores (o con tres nodos donde solo uno es
   controlador y otro es segundo cómputo) no proporciona alta disponibilidad de MariaDB/Galera y
   RabbitMQ?
3. Da un ejemplo de una operación de automatización **idempotente** y un contraejemplo **no
   idempotente**, y explica por qué la idempotencia es valiosa al desplegar con Kolla-Ansible.

---

# Parte B · Administración práctica

Este módulo es teórico. Las comprobaciones siguientes se ejecutarán en la fase **E2**, durante la
preparación de los nodos (virtuales o físicos). Se presentan aquí para que conozcas desde el primer
día los comandos exactos que verifican la virtualización por hardware.

> 🟦 **Todos los comandos de esta sección están PROPUESTOS.** No se han ejecutado todavía. Las
> salidas mostradas son patrones ilustrativos del formato esperado, nunca resultados reales.

### B.1 Verificar la virtualización por hardware en la CPU

> Se ejecuta en: **nodo Linux de cómputo o VM de laboratorio** · usuario estándar con `sudo`.

```bash
# 🟦 PROPUESTO — extensión de virtualización expuesta por la CPU (vmx en Intel, svm en AMD)
grep -Ec '(vmx|svm)' /proc/cpuinfo

# Inventario genérico de procesador y discos (solo lectura)
lscpu | grep -E 'Architecture|Model name|Socket|Thread|Virtualization'
lsblk

# Dispositivo KVM disponible
ls -l /dev/kvm

# Herramienta de comprobación (paquete cpu-checker en Ubuntu)
sudo apt update && sudo apt install -y cpu-checker
kvm-ok
```

Patrón esperado en un sistema con virtualización por hardware disponible y habilitada:

```text
INFO: /dev/kvm exists
KVM acceleration can be used
```

Interpretación: `vmx` indica Intel VT-x y `svm` indica AMD-V. Como `grep -Ec` cuenta las líneas que
contienen la bandera y `/proc/cpuinfo` tiene un bloque por cada **hilo lógico** (o vCPU en una VM),
el resultado esperado es el número de hilos lógicos que exponen la extensión, no solo el número de
núcleos físicos. Un resultado `0` significa que la virtualización está desactivada en BIOS/UEFI o
que el hipervisor anfitrión (por ejemplo, Hyper-V) no la está exponiendo a la máquina virtual.

### B.2 Verificar los módulos KVM cargados en el kernel

```bash
# 🟦 PROPUESTO
lsmod | grep -E '^kvm'
# Esperado: kvm junto con kvm_intel (CPU Intel) o kvm_amd (CPU AMD)

dmesg | grep -iE 'kvm|vmx|svm'
```

### B.3 Verificar libvirt y QEMU (solo en un nodo de pruebas desechable)

> ⚠️ **Restricción crítica en despliegues con Kolla-Ansible:** Kolla-Ansible ejecuta `libvirtd`
> **dentro del contenedor `nova_libvirt`** en cada nodo de cómputo. Instalar `libvirtd` en el host
> de un nodo de cómputo entra en conflicto con ese contenedor. En los nodos de cómputo del
> laboratorio solo verificas `kvm-ok`, `/dev/kvm` y los módulos `kvm*`, y luego ejecutas `virsh`
> dentro del contenedor (`sudo docker exec nova_libvirt virsh list --all`, verificando el nombre
> exacto del contenedor con `docker ps` en E3). Los comandos siguientes aplican únicamente a un
> **nodo de pruebas desechable** que se reinstala después (ver laboratorio M0-01).

```bash
# 🟦 PROPUESTO — solo en nodo de pruebas desechable (nunca en nodos de cómputo con Kolla)
sudo apt install -y qemu-kvm libvirt-daemon-system virtinst bridge-utils

virsh -v
systemctl status libvirtd
virsh capabilities | head -n 40
```

> 📘 **Nota de versión contrastada (2026-12-26):** según [packages.ubuntu.com](https://packages.ubuntu.com/),
> `libvirt-daemon` corresponde a la serie **`10.0.x`** (`10.0.0`) en **Ubuntu 24.04 LTS (Noble)**
> (única versión de Ubuntu soportada como host en Kolla-Ansible 2026.1). Consulta la selección de
> SO en [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261).

### B.4 Verificar la pertenencia del usuario al grupo `libvirt`

En un nodo de pruebas donde uses `virsh` como usuario estándar, necesitas pertenecer al grupo
`libvirt` para evitar errores `permission denied`:

```bash
# 🟦 PROPUESTO
id -nG
sudo usermod -aG libvirt "$USER"
# Cierra y vuelve a abrir la sesión para aplicar el cambio de grupo
```

---

# Parte C · Laboratorios

## Laboratorio M0-01 · Diagnóstico de la capacidad de virtualización

> 🟦 **Propuesto.** Se ejecuta en E2 sobre un nodo de pruebas desechable. Archiva la evidencia real
> en `evidencias/2026.1/`.

| Campo | Descripción |
|---|---|
| **Objetivo** | Determinar si un nodo Linux (físico o VM) es apto para alojar máquinas virtuales con aceleración KVM y documentar el resultado |
| **Conocimientos necesarios** | Parte A de M0 y manejo básico de Linux |
| **Requisitos** | Acceso SSH a un nodo Ubuntu 24.04 LTS (Noble). ⚠️ Usa un **nodo de pruebas desechable** si vas a instalar `libvirtd` en el host; en nodos de cómputo de Kolla omite el paso 4 |
| **Arquitectura** | Un solo nodo; comprobación de diagnóstico |
| **Procedimiento** | 1. Comprobar extensión de CPU (`vmx`/`svm`). 2. Comprobar `/dev/kvm` y `kvm-ok`. 3. Comprobar módulos `kvm*`. 4. Comprobar `libvirt` (solo en nodo de pruebas). 5. Archivar el informe en `evidencias/2026.1/`. |
| **Resultado esperado** | Informe con las cuatro comprobaciones y su interpretación |
| **Comprobaciones** | `grep -Ec '(vmx\|svm)' /proc/cpuinfo` > 0; `/dev/kvm` existe; `kvm-ok` confirma aceleración KVM |
| **Problemas frecuentes** | Consulta la tabla D.4 más abajo |

**Comandos del laboratorio (🟦 Propuesto):**

```bash
echo "=== 1. Extensión de CPU (hilos lógicos) ==="
grep -Ec '(vmx|svm)' /proc/cpuinfo

echo "=== 2. Dispositivo KVM ==="
ls -l /dev/kvm 2>&1

echo "=== 3. Módulos del kernel ==="
lsmod | grep -E '^kvm' 2>&1

echo "=== 4. libvirt (solo en nodo de pruebas) ==="
virsh -v 2>&1
systemctl is-active libvirtd 2>&1
```

**Patrón de salida esperada (ilustrativo, no es una ejecución real):**

```text
=== 1. Extensión de CPU (hilos lógicos) ===
<N>                 # número de hilos lógicos (o vCPU) con vmx o svm; 0 si no está habilitada
=== 2. Dispositivo KVM ===
crw-rw---- 1 root kvm 10, 232 ... /dev/kvm
=== 3. Módulos del kernel ===
kvm_intel (o kvm_amd) ...
kvm                   ...
=== 4. libvirt (solo en nodo de pruebas) ===
10.0.0              # Ubuntu 24.04 LTS (Noble)
active
```

---

# Parte D · Evaluación

## D.1 Preguntas integradoras

*(Responde sin consultar apuntes y contrasta tus respuestas con el solucionario separado en
[exams/cuestionarios/m0-m1-solucionario.md](../../exams/cuestionarios/m0-m1-solucionario.md).)*

1. ¿Qué requisitos documenta Microsoft para habilitar virtualización anidada en Hyper-V según si el
   procesador del host es AMD o Intel? ¿Por qué KVM sobre Hyper-V sigue considerándose un entorno
   no soportado oficialmente y qué debes demostrar dentro de la VM antes de desplegar Nova?
2. Explica la diferencia entre QEMU con KVM y QEMU en modo TCG. ¿Por qué afecta al rendimiento y
   no a la funcionalidad básica?
3. Describe las responsabilidades exactas de KVM, QEMU, libvirt y Nova en la creación de una
   instancia.
4. Compara IaaS, PaaS y SaaS indicando al menos dos capas que cambia de dueño entre cada modelo y
   justificando en cuál se ubica OpenStack.
5. ¿Qué significa el sobrecompromiso (*overcommit*) de CPU y por qué, en contraste, nunca debes
   asignar el 100 % de la RAM del host a las máquinas virtuales?
6. Distingue con un ejemplo real un volumen de Cinder, una instantánea (*snapshot*) y una copia de
   seguridad (*backup*).
7. Explica cómo colaboran un puente virtual (OVS), un túnel VXLAN, un enrutador de Neutron, una IP
   flotante y un grupo de seguridad para que puedas conectarte por SSH a una instancia privada.
8. ¿Por qué OpenStack utiliza API REST sobre HTTP/JSON para todos sus servicios y qué ventaja
   práctica te da eso al depurar fallos con `openstack --debug`?

## D.2 Ejercicio de administración

Cuando dispongas de un nodo Linux del laboratorio (virtual o físico), determina sin mirar apuntes:

1. Si la CPU expone virtualización por hardware y si se trata de `vmx` (Intel) o `svm` (AMD).
2. Si existe `/dev/kvm`, cuáles son sus permisos y qué módulos `kvm*` están cargados.
3. Qué discos y particiones existen (`lsblk`) y cuánta memoria RAM libre hay (`free -h`).
4. En un nodo de pruebas desechable, si `libvirtd` está activo y qué versión devuelve `virsh -v`.

Entrega: un archivo en `evidencias/2026.1/` con los comandos ejecutados, la salida real y tu conclusión.

## D.3 Escenario práctico

> **Escenario.** Te entregan un nodo Linux nuevo y debes emitir un veredicto técnico sobre si sirve
> como nodo de cómputo para OpenStack 2026.1 Gazpacho. Documenta qué comprobaciones de solo lectura
> ejecutarías (`lscpu`, `grep`, `/dev/kvm`, `lsblk`, `ip -br link`, memoria y versión del SO) y qué
> recomendarías exactamente si `kvm-ok` falla o si el nodo solo tiene una tarjeta de red.

## D.4 Resolución de incidencias

| Síntoma | Causa probable | Comprobación | Solución |
|---|---|---|---|
| `kvm-ok` indica que KVM no puede usarse | Virtualización deshabilitada en BIOS/UEFI o no expuesta por Hyper-V | `grep -Ec '(vmx\|svm)' /proc/cpuinfo` devuelve `0` | Activar VT-x/AMD-V en BIOS/UEFI o activar `ExposeVirtualizationExtensions` en Hyper-V (VM apagada) |
| `/dev/kvm` no existe pese a haber bandera `vmx`/`svm` | Módulo del kernel `kvm` no cargado | `lsmod \| grep kvm` vacío | Cargar `sudo modprobe kvm_intel` (Intel) o `sudo modprobe kvm_amd` (AMD) |
| `virsh: permission denied` (nodo de pruebas) | Usuario fuera del grupo `libvirt` | `id -nG` | `sudo usermod -aG libvirt "$USER"` y reabrir sesión |
| `libvirtd` inactivo (nodo de pruebas) | Servicio detenido | `systemctl status libvirtd` | `sudo systemctl enable --now libvirtd` |
| Las instancias van extremadamente lentas | QEMU operando en modo TCG sin KVM | Comprobar `<domain type='kvm'>` en la definición del dominio | Resolver el acceso a `/dev/kvm` y fijar `nova_compute_virt_type: "kvm"` |

---

## Referencias

- [NIST SP 800-145 — The NIST Definition of Cloud Computing](https://csrc.nist.gov/pubs/sp/800/145/final) (Mell y Grance, septiembre de 2011; consultada el 2026-12-22)
- [KVM — documentación del kernel Linux](https://docs.kernel.org/virt/kvm/index.html) (consultada el 2026-12-22)
- [Kolla-Ansible 2026.1 — support matrix](https://docs.openstack.org/kolla-ansible/2026.1/user/support-matrix.html) y [quickstart](https://docs.openstack.org/kolla-ansible/2026.1/user/quickstart.html) (consultadas el 2026-12-26)
- [Microsoft — Enable nested virtualization](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/enable-nested-virtualization) (consultada el 2026-12-22)
- [Paquetes oficiales de Ubuntu (`libvirt-daemon`)](https://packages.ubuntu.com/) (consultada el 2026-12-22)

---

**Glosario de apoyo:** [Glosario de fundamentos y OpenStack](glosario.md) ·
**Siguiente módulo:** [M1 · Visión general de OpenStack](m1-vision-general-de-openstack.md)
