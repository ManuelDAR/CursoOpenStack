# Solucionario M0–M1

> Respuestas comentadas de [m0-m1-cuestionario.md](m0-m1-cuestionario.md), correspondientes a todas
> las secciones «Comprueba lo aprendido» y a las preguntas D.1 de M0 y M1. Consulta este archivo
> **solo después de haber redactado tus respuestas**. Todas las explicaciones se apoyan en las
> fuentes oficiales citadas en los módulos.

---

## Bloque M0 · Fundamentos de cloud y virtualización

### Respuestas a «Comprueba lo aprendido» (A.1 – A.6)

1. **Falla el autoservicio bajo demanda (*on-demand self-service*)** (y habitualmente también la
   elasticidad rápida). Según el NIST SP 800-145, el consumidor debe poder aprovisionar recursos de
   manera unilateral y automática sin intervención humana del proveedor. Un entorno virtualizado
   gestionado mediante tiques manuales es virtualización tradicional, no computación en la nube.
2. **IaaS frente a PaaS y cambio de rol:** en **IaaS** el cliente gestiona el sistema operativo,
   sus parches, el *middleware*, el entorno de ejecución, los datos y las aplicaciones; en **PaaS**
   el proveedor asume el sistema operativo, el *middleware* y el entorno de ejecución, y el cliente
   solo gestiona sus aplicaciones y datos. Al pasar de consumir una nube pública a administrar
   OpenStack cambias de bando: **tú eres el proveedor del IaaS** y los usuarios y equipos que crean
   instancias son tus clientes internos.
3. **Plano de control frente a plano de datos:** `nova-api` pertenece al **plano de control**. Si se
   detiene, las instancias ya activas en los nodos de cómputo (**plano de datos**) **siguen
   funcionando con normalidad**, pero ningún usuario podrá lanzar instancias nuevas ni consultar o
   modificar recursos de Nova hasta recuperar `nova-api`.
4. **Contenedor frente a máquina virtual:** un contenedor no virtualiza hardware ni ejecuta su
   propio kernel; es un proceso aislado (*namespaces* y *cgroups*) que **comparte el kernel Linux
   del host anfitrión**. **Contraejemplo:** ejecutar un sistema operativo Windows completo dentro de
   un host Linux no es posible con un contenedor Linux; exige una máquina virtual con un hipervisor.
5. **Imprecisiones:** Nova **no** habla directamente con KVM ni emula discos; Nova es un orquestador
   que usa el controlador `libvirt`, y es **QEMU** quien emula los dispositivos apoyándose en el
   módulo **KVM** del kernel. Cadena completa: `Usuario (CLI/Horizon) → Nova API → Nova Scheduler
   (+ Placement) → Nova Conductor → Nova Compute → libvirtd (contenedor nova_libvirt en Kolla) →
   QEMU/KVM → máquina virtual invitada`.
6. **KVM frente a TCG y comprobación de `/dev/kvm`:** con KVM el código invitado corre directamente
   en la CPU física mediante VT-x/AMD-V (rendimiento cercano al nativo); sin KVM (modo TCG), QEMU
   traduce instrucción por instrucción por software (órdenes de magnitud más lento). Como Microsoft
   no soporta oficialmente hipervisores distintos de Hyper-V dentro de una VM Hyper-V, es
   obligatorio demostrar en el lab M2-1-01 que `/dev/kvm` existe y que el dominio usa `kvm`.
7. **Imagen, *flavor* e instancia:** la **imagen** (Glance) aporta la plantilla de disco inmutable
   del sistema operativo; el ***flavor*** (Nova) define los recursos virtuales (vCPU, RAM, disco
   efímero); al combinarlos se crea una **instancia** única en Nova. Editar un archivo dentro de la
   instancia **nunca** altera la imagen de Glance porque cada instancia recibe su propia copia de
   disco.
8. **Disco efímero frente a volumen Cinder:** al eliminar la instancia, el disco efímero del *flavor*
   **se destruye con ella** y se pierden sus datos. Un **volumen de Cinder** tiene ciclo de vida
   independiente: al borrar la instancia el volumen sobrevive con los datos intactos y puede
   adjuntarse a otra instancia.
9. **Objetos frente a bloques:** las diez millones de facturas PDF accesibles por HTTP corresponden
   a almacenamiento de objetos (**Swift**), por su acceso REST nativo, metadatos y escalabilidad
   horizontal. La base de datos transaccional que necesita `ext4` y baja latencia corresponde a
   almacenamiento de bloques (**Cinder**), que presenta un dispositivo crudo montable en la VM.
10. **Instantánea frente a copia de seguridad:** una instantánea (*snapshot*) sobre LVM reside en el
    **mismo *backend* y disco** que el volumen original y depende de él mediante *copy-on-write*. Si
    falla el disco o el nodo de almacenamiento pierdes el volumen y sus instantáneas. Una copia de
    seguridad (*backup*) exporta una copia completa e independiente a otro almacenamiento separado.
11. **Jerarquía LVM en el laboratorio:** uno o más discos o particiones se inicializan como
    **volúmenes físicos (PV)**, se agrupan en el **grupo de volúmenes (VG) `cinder-volumes`**
    exigido por Kolla-Ansible y, a partir de ese espacio común, Cinder crea dinámicamente un
    **volumen lógico (LV)** por cada volumen virtual (y sus instantáneas).
12. **VLAN frente a VXLAN:** VLAN etiqueta tramas con 802.1Q (límite de 4094 redes) y obliga a
    configurar puertos *trunk* en los conmutadores físicos. VXLAN encapsula tramas L2 dentro de
    paquetes UDP/IP normales (más de 16 millones de redes virtuales), de modo que el tráfico viaja
    por la red IP existente entre nodos y cualquier usuario puede crear redes privadas autoservicio
    sin tocar los conmutadores físicos.
13. **IP flotante y NAT:** **no**, `ip addr` dentro de la instancia solo muestra su dirección IP
    privada fija. La IP flotante vive en el enrutador virtual de Neutron, que aplica NAT 1:1 (DNAT
    al tráfico entrante y SNAT al saliente) para traducir entre la IP flotante externa y la IP
    privada del puerto de la instancia.
14. **Causas probables en Neutron:** (1) el **grupo de seguridad** asociado al puerto de la
    instancia no tiene reglas de entrada (*ingress*) que permitan ICMP y TCP 22 (recuerda que por
    defecto bloquea toda entrada); (2) un fallo en el **enrutador virtual** o su puerta de enlace
    externa, en el agente L3/OVS, o en la visibilidad de red del host hacia la red externa (`br-ex`).
15. **Región frente a AZ y `401` frente a `403`:** una **región** es un despliegue completo e
    independiente con sus propios endpoints (p. ej. distinta ciudad); una **zona de disponibilidad**
    es una agrupación lógica de nodos dentro de una misma región para aislar dominios de fallo. En
    HTTP, **`401 Unauthorized`** indica fallo de **autenticación** (credenciales erróneas o token
    caducado), mientras que **`403 Forbidden`** indica fallo de **autorización** (estás autenticado,
    pero tu rol no tiene permiso según `policy.yaml`).
16. **Quórum y alta disponibilidad:** MariaDB/Galera y RabbitMQ requieren **mayoría (quórum)** para
    evitar divisiones de estado (*split-brain*). Con dos controladores, si uno cae queda solo el
    50 % (sin mayoría); con un único controlador y otro nodo dedicado a cómputo tampoco hay
    redundancia del plano de control. El mínimo para HA del controlador son **tres controladores**.
17. **Idempotencia:** ejemplo idempotente: una tarea de Ansible (`lineinfile` o `package: state=present`)
    que garantiza que un paquete está instalado o que una entrada existe una sola vez en
    `/etc/hosts`. Contraejemplo no idempotente: ejecutar `echo "172.16.10.11 controller01" >> /etc/hosts`
    sin comprobar duplicados. En Kolla-Ansible la idempotencia permite relanzar `deploy` o
    `reconfigure` tras corregir un parámetro sin destruir ni duplicar lo que ya estaba correcto.

### Respuestas a las preguntas integradoras (M0 D.1)

18. **Virtualización anidada en Hyper-V:** Microsoft exige para procesadores **AMD** un host
    **Windows 11 o Windows Server 2022 o superior** con versión de configuración de VM **9.3+**;
    para **Intel**, **Windows 10 o Windows Server 2016 o superior** con versión **8.0+**. KVM sobre
    Hyper-V no está soportado oficialmente porque Microsoft solo cubre Hyper-V como hipervisor
    invitado. Por eso debes demostrar en el lab M2-1-01 que existen `vmx`/`svm`, `/dev/kvm`,
    `kvm_amd`/`kvm_intel`, `kvm-ok` válido y arranque de un dominio con aceleración `kvm`.
19. **QEMU con KVM frente a TCG:** la funcionalidad emulada (placa, discos, tarjetas de red) es la
    misma, pero con KVM las instrucciones del SO invitado se ejecutan directamente en la CPU física,
    mientras que TCG las traduce una por una por software, degradando el rendimiento en órdenes de
    magnitud.
20. **Cadena KVM/QEMU/libvirt/Nova:** **Nova** orquesta qué instancia crear y en qué nodo;
    **libvirt** (`libvirtd` en el contenedor `nova_libvirt`) ofrece la API estándar y gestiona el
    XML del dominio; **QEMU** emula el hardware y ejecuta el proceso; **KVM** habilita la ejecución
    directa asistida por hardware a través de `/dev/kvm`.
21. **Comparativa IaaS/PaaS/SaaS:** de local a **IaaS** pasan al proveedor red física,
    almacenamiento físico, servidores y virtualización; de IaaS a **PaaS** pasan al proveedor
    sistema operativo, *middleware* y entorno de ejecución; de PaaS a **SaaS** pasa al proveedor la
    aplicación completa. **OpenStack** se ubica en **IaaS**.
22. **Sobrecompromiso de CPU frente a RAM:** el sobrecompromiso de CPU es seguro en ratios
    moderados porque el planificador reparte el tiempo de procesador y no todas las VMs saturan a la
    vez. En cambio, agotar la RAM física del host fuerza *swap* intenso o provoca que el kernel mate
    procesos (*OOM killer*), desestabilizando tanto al host como a los contenedores y VMs.
23. **Volumen, instantánea y copia de seguridad:** ejemplo: el disco de datos de una base de datos
    es un **volumen** de Cinder; tomar una captura rápida justo antes de una migración de esquema es
    una **instantánea** (en el mismo *backend* LVM); exportar una copia completa nocturna hacia
    Swift o un almacenamiento separado es una **copia de seguridad**.
24. **Camino SSH completo en Neutron:** la instancia se conecta mediante un puerto al puente **OVS**
    (`br-int`); si el tráfico cruza entre nodos, viaja encapsulado por **VXLAN** (`br-tun`); el
    **enrutador virtual** traduce tu conexión entrante dirigida a la **IP flotante** hacia la IP
    privada mediante DNAT; finalmente el **grupo de seguridad** valida que exista una regla de
    entrada permitiendo TCP 22 y deja pasar el paquete (y la respuesta saliente por ser con estado).
25. **API REST y `--debug`:** que todos los servicios expongan API REST sobre HTTP/JSON unifica el
    acceso de Horizon, la CLI y los SDK. Al añadir `--debug` en la CLI ves exactamente la petición
    URL, las cabeceras, el cuerpo JSON y el código HTTP de error (`401`, `403`, `404`, `500`), lo
    que permite localizar al instante qué servicio rechazó la orden y por qué.

---

## Bloque M1 · Visión general de OpenStack

### Respuestas a «Comprueba lo aprendido» (M1-A.1 – M1-A.5)

1. **Origen en 2010:** **Nova** (cómputo, procedente del proyecto *Nebula* de la **NASA**) y
   **Swift** (almacenamiento de objetos, procedente de *Cloud Files* de **Rackspace**). La primera
   versión oficial fue *Austin* en octubre de 2010.
2. **Gobernanza abierta:** el Comité Técnico (TC) y los PTL electos dentro de la OpenInfra
   Foundation (entidad sin ánimo de lucro) garantizan una gobernanza neutral orientada a la
   comunidad, evitando que un único fabricante secuestre el proyecto o imponga dependencias cerradas.
3. **Elección de 2026.1 Gazpacho e higiene de seguridad:** Caracal 2024.1 pasó a estado
   *Unmaintained* y dejó de ofrecer imágenes públicas preconstruidas descargables (archivado en
   `CARACAL-2024.1-ESTADO.md`), lo que impedía desplegar el laboratorio sin construir imágenes a
   mano. Por ello el curso se despliega mediante **instalación nueva** sobre **OpenStack 2026.1
   Gazpacho** (lanzamiento SLURP en estado *Maintained* hasta 2027-10-27). Aun siendo una versión
   mantenida, las imágenes de `quay.io/openstack.kolla` son de evaluación y sigue siendo
   irrenunciable desplegar en un **laboratorio aislado**, sin exponer Horizon ni las API a
   Internet, con contraseñas exclusivas y sin datos reales.
4. **Equivalencias de servicios núcleo:** máquinas virtuales → **Nova**; discos persistentes →
   **Cinder**; red virtual privada y cortafuegos → **Neutron**; identidad y control de accesos →
   **Keystone** (y **Glance** para el catálogo de imágenes base).
5. **Heat, Octavia y Ceilometer/Aodh fuera del COA:** tras verificar la lista oficial en
   `openstack.org/coa/requirements/` (2026-12-22), ninguno de esos tres servicios aparece en los
   seis dominios evaluados por el COA (Compute, Networking, Identity, Block Storage, Object Storage
   e Image Management). Mirantis no define el examen; por eso esos servicios se sitúan en la hoja
   de ruta de *Integrator* para no diluir el tiempo de estudio del COA.
6. **Infraestructura compartida:** **MariaDB** persiste el estado de los servicios; **RabbitMQ**
   transporta mensajes asíncronos entre procesos (p. ej. de `nova-api`/`nova-conductor` a
   `nova-compute`); **Memcached** cachea validaciones de tokens y sesiones; **Placement** mantiene
   el inventario real de recursos. Si cae RabbitMQ, los servicios de API no pueden entregar órdenes
   a `nova-compute`, `neutron-agent` ni `cinder-volume`, paralizando cualquier nueva creación.
7. **Esquema de 2 NIC:** **NIC1** transporta gestión, API, túneles VXLAN y almacenamiento (con
   salida a Internet para descargar paquetes e imágenes). **NIC2** se conecta al puente externo
   `br-ex` de Open vSwitch para la red plana (`flat`) de proveedor y debe permanecer activa **sin
   dirección IP** en el sistema operativo para que Neutron controle el encaminamiento hacia el
   exterior sin conflictos.
8. **Funcionamiento del archivo RC:** `admin-openrc.sh` solo exporta variables de entorno
   (`OS_AUTH_URL`, `OS_USERNAME`, `OS_PASSWORD`, `OS_PROJECT_NAME`, etc.). Cada vez que invocas el
   comando `openstack`, el cliente lee esas variables y negocia un token fresco con Keystone (salvo
   configuración explícita de caché).
9. **Error *No valid host was found*:** ocurre en la fase de **planificación (`nova-scheduler` +
   Placement)** o al reintentar el lanzamiento en `nova-compute`. Dos comprobaciones inmediatas:
   (1) `openstack compute service list` para verificar que `nova-compute` está `enabled` y `up`;
   (2) `openstack resource provider list` / `usage show` (o logs de `nova-scheduler`/`nova-compute`)
   para comprobar que hay capacidad real de vCPU/RAM/disco y que los filtros no excluyen todos los
   nodos.
10. **Placement frente a `hypervisor stats show`:** en Nova la ruta heredada
    `GET /os-hypervisors/statistics` fue eliminada a partir de la microversión **2.88** porque sus
    datos eran redundantes o inexactos tras la extracción de Placement. En Gazpacho 2026.1 la
    fuente autoritativa de inventario y uso de recursos es la API de **Placement** (`osc-placement`).
11. **Todo en uno frente a multinodo:** el todo en uno (Perfil A) permite validar rápido el entorno
    y practicar la CLI con menos recursos, pero oculta el tráfico VXLAN entre hosts, el reparto de
    agentes de red y los fallos aislados de `nova-compute` o `cinder-volume`, competencias reales
    que sí entrenas en multinodo (Perfiles B y C).
12. **DevStack frente a Kolla-Ansible:** **DevStack** despliega desde el código de desarrollo
    modificando directamente el sistema anfitrión (ideal para desarrolladores y pruebas efímeras).
    **Kolla-Ansible** despliega en contenedores reproducibles, permite fijar la versión exacta
    (`2026.1` en rama `stable/2026.1`), soporta topología multinodo y refleja prácticas de
    producción.

### Respuestas a las preguntas integradoras (M1 D.1)

13. **Keystone como punto de entrada:** todos los servicios verifican un token emitido por Keystone
    antes de atender peticiones. Si Keystone está caído o no puede validar el token, el servicio
    rechaza la petición (`401 Unauthorized` o error de servicio) y no es posible operar la nube.
14. **Flujo completo de creación de una instancia:** (1) autenticación en **Keystone** (token y
    catálogo) → (2) petición HTTP `POST` a **Nova API** → (3) validación de token, RBAC
    (`policy.yaml`) y cuotas → (4) planificación en **`nova-scheduler` + Placement** → (5) orden vía
    RabbitMQ/`nova-conductor` hacia **`nova-compute`** → (6) descarga de imagen desde **Glance**,
    creación de puerto/IP en **Neutron**, adjunto de volumen en **Cinder** si aplica y arranque del
    dominio mediante **libvirt/QEMU/KVM** → (7) configuración OVS/DHCP/security groups/metadatos y
    estado `ACTIVE`.
15. **NIC1 frente a NIC2:** NIC1 transporta el tráfico de control, API, túneles VXLAN entre nodos y
    almacenamiento (con acceso controlado a Internet). NIC2 está dedicada a la red externa/proveedor
    (`br-ex`, plana y aislada, sin IP en el host) desde donde salen las IP flotantes.
16. **Placement:** servicio encargado de registrar inventarios y asignaciones de recursos de los
    proveedores físicos (CPU, RAM, disco). Se extrajo de Nova en **Stein** y quedó completamente
    separado en **Train**; hoy `nova-scheduler` depende obligatoriamente de él para ubicar
    instancias.
17. **Ciclo semestral y trazabilidad de versión:** al publicarse dos versiones al año, comandos,
    políticas RBAC por defecto y rutas de API cambian entre ciclos. Registrar la versión desplegada
    en el laboratorio (2026.1 Gazpacho) y recordar que la referencia del COA (Caracal 2024.1) es
    una **inferencia** (consulta a OpenInfra sin respuesta) permite explicar cualquier diferencia
    documental, de RBAC o de CLI con rigor técnico.
18. **Peso de Compute + Networking:** suman el **65 %** del examen (Nova 35 % + Neutron 30 %). La
    planificación del estudio y el mayor volumen de laboratorios progresivos y escenarios abiertos
    deben concentrarse en M5–M8.
19. **Proyectos no obligatorios:** OpenStack es modular y muchos proyectos son opcionales. Ejemplos:
    (1) puedes operar una nube completa con Nova, Neutron, Keystone, Glance y Cinder sin desplegar
    **Heat** ni **Octavia**; (2) puedes prescindir de **Ironic** si solo gestionas máquinas
    virtuales con KVM y no aprovisionas hardware físico.
