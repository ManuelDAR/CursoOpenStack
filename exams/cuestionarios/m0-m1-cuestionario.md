# Cuestionario M0–M1 · Fundamentos y visión general

> Recopilación de las preguntas de comprobación («Comprueba lo aprendido») y de las secciones D.1
> de [M0](../../docs/01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md) y
> [M1](../../docs/01-fundamentos/m1-vision-general-de-openstack.md). Responde sin consultar los
> apuntes y corrige después tu trabajo comparándolo con el
> [solucionario separado](m0-m1-solucionario.md) y la [rúbrica](rubrica.md).

---

## Bloque M0 · Fundamentos de cloud y virtualización

### Comprueba lo aprendido — Sección A.1 (Computación en la nube)

1. Una empresa virtualiza treinta servidores físicos, pero cada vez que un equipo necesita una
   máquina virtual debe abrir una solicitud que un técnico resuelve a mano en cuarenta y ocho horas.
   Según el NIST SP 800-145, ¿qué característica esencial falla y por qué no es todavía una nube?
2. Explica la diferencia entre administrar una aplicación sobre IaaS frente a PaaS, e indica qué
   cambia en tu papel cuando pasas de consumir una nube pública a administrar OpenStack.
3. Si el servicio `nova-api` se detiene en el controlador, ¿qué sucede con las instancias que ya
   están ejecutándose en el nodo de cómputo y qué sucede si un usuario intenta lanzar una nueva?
   Justifícalo usando los conceptos de plano de control y plano de datos.

### Comprueba lo aprendido — Sección A.2 (Virtualización, contenedores y hardware directo)

4. ¿Por qué es técnicamente incorrecto afirmar que un contenedor de Docker es simplemente «una
   máquina virtual ligera»? Menciona la diferencia clave en el kernel y pon un contraejemplo.
5. Si un administrador afirma «Nova usa KVM directamente para emular los discos y arrancar la
   máquina virtual», ¿qué imprecisiones contiene esa frase? Traza la cadena completa desde el
   usuario hasta el proceso QEMU/KVM.
6. ¿Qué diferencia real percibirás entre ejecutar QEMU con aceleración KVM frente a QEMU en modo
   TCG, y por qué es obligatorio comprobar `/dev/kvm` cuando usas Hyper-V como host de laboratorio?

### Comprueba lo aprendido — Sección A.3 (Máquina virtual, instancia, imagen y *flavor*)

7. Explica la relación entre imagen, *flavor* e instancia en OpenStack. Si modificas un archivo de
   configuración dentro de una instancia en ejecución, ¿se altera la imagen almacenada en Glance?
8. ¿Qué diferencia existe entre eliminar una instancia cuyo disco raíz es el disco efímero del
   *flavor* frente a una que guarda sus datos en un volumen de Cinder?

### Comprueba lo aprendido — Sección A.4 (Almacenamiento en la nube)

9. Un equipo quiere guardar diez millones de facturas en PDF a las que accederán aplicaciones web
   mediante URLs HTTP y, por otro lado, desplegar una base de datos transaccional que necesita un
   sistema de archivos `ext4` de baja latencia. ¿Qué servicio de OpenStack corresponde a cada caso
   y por qué?
10. Explica con tus palabras por qué una instantánea (*snapshot*) de Cinder sobre LVM no sustituye
    a una copia de seguridad (*backup*).
11. ¿Qué relación guardan los volúmenes físicos (PV), el grupo de volúmenes `cinder-volumes` (VG) y
    los volúmenes lógicos (LV) en un nodo de almacenamiento de nuestro laboratorio?

### Comprueba lo aprendido — Sección A.5 (Redes virtuales)

12. Explica la diferencia entre VLAN y VXLAN en OpenStack y justifica por qué VXLAN permite a los
    usuarios crear sus propias redes privadas sin tocar la configuración de los conmutadores físicos.
13. Si entras por consola en una instancia que tiene asignada una IP flotante y ejecutas `ip addr`,
    ¿aparecerá la IP flotante configurada en su interfaz de red? Explica por qué usando el concepto
    de NAT.
14. Creas una instancia con IP flotante en una red privada conectada a un enrutador hacia la red
    externa, pero `ping` y `ssh` fallan por tiempo de espera agotado. Menciona dos causas probables
    relacionadas con Neutron antes de sospechar del sistema operativo de la instancia.

### Comprueba lo aprendido — Sección A.6 (Organización, límites, interfaces y automatización)

15. Explica la diferencia entre una **región** y una **zona de disponibilidad** en OpenStack, y
    aclara por qué un error `401 Unauthorized` al llamar a una API REST no tiene la misma causa que
    un error `403 Forbidden`.
16. ¿Por qué un laboratorio con dos nodos controladores (o con tres nodos donde solo uno es
    controlador y otro es segundo cómputo) no proporciona alta disponibilidad de MariaDB/Galera y
    RabbitMQ?
17. Da un ejemplo de una operación de automatización **idempotente** y un contraejemplo **no
    idempotente**, y explica por qué la idempotencia es valiosa al desplegar con Kolla-Ansible.

### Preguntas integradoras — M0 D.1

18. ¿Qué requisitos documenta Microsoft para habilitar virtualización anidada en Hyper-V según si
    el procesador del host es AMD o Intel? ¿Por qué KVM sobre Hyper-V sigue considerándose un
    entorno no soportado oficialmente y qué debes demostrar dentro de la VM antes de desplegar Nova?
19. Explica la diferencia entre QEMU con KVM y QEMU en modo TCG. ¿Por qué afecta al rendimiento y
    no a la funcionalidad básica?
20. Describe las responsabilidades exactas de KVM, QEMU, libvirt y Nova en la creación de una
    instancia.
21. Compara IaaS, PaaS y SaaS indicando al menos dos capas que cambian de dueño entre cada modelo y
    justificando en cuál se ubica OpenStack.
22. ¿Qué significa el sobrecompromiso (*overcommit*) de CPU y por qué, en contraste, nunca debes
    asignar el 100 % de la RAM del host a las máquinas virtuales?
23. Distingue con un ejemplo real un volumen de Cinder, una instantánea (*snapshot*) y una copia de
    seguridad (*backup*).
24. Explica cómo colaboran un puente virtual (OVS), un túnel VXLAN, un enrutador de Neutron, una IP
    flotante y un grupo de seguridad para que puedas conectarte por SSH a una instancia privada.
25. ¿Por qué OpenStack utiliza API REST sobre HTTP/JSON para todos sus servicios y qué ventaja
    práctica te da eso al depurar fallos con `openstack --debug`?

---

## Bloque M1 · Visión general de OpenStack

### Comprueba lo aprendido — Sección M1-A.1 (Historia, gobernanza y versiones)

1. ¿Qué dos proyectos originales impulsaron la creación de OpenStack en 2010 y qué organizaciones
   aportaron cada uno?
2. ¿Por qué existe un Comité Técnico (TC) y líderes de proyecto (PTL) dentro de la OpenInfra
   Foundation en lugar de que una sola empresa controle OpenStack?
3. ¿Por qué el laboratorio del curso utiliza **OpenStack 2026.1 Gazpacho** (SLURP, *Maintained*)
   mediante instalación nueva en lugar de 2024.1 Caracal, y qué reglas de higiene de seguridad
   siguen siendo irrenunciables al desplegarlo?

### Comprueba lo aprendido — Sección M1-A.2 (Catálogo y equivalencias)

4. Un compañero familiarizado con nubes públicas te pregunta qué servicios de OpenStack necesita
   para sustituir un entorno con máquinas virtuales, discos persistentes, red virtual privada y
   control de accesos. ¿Qué cuatro proyectos núcleo le indicarías y qué hace cada uno?
5. ¿Por qué **Heat**, **Octavia** y **Ceilometer/Aodh** aparecen en algunos cursos comerciales de
   administración pero en este repositorio se sitúan en la hoja de ruta de *Integrator* y no en los
   módulos COA?

### Comprueba lo aprendido — Sección M1-A.3 (Arquitectura y red)

6. ¿Qué papel cumplen **MariaDB**, **RabbitMQ**, **Memcached** y **Placement** en el plano de
   control de OpenStack, y por qué un fallo de RabbitMQ paraliza el lanzamiento de nuevas
   instancias?
7. En el esquema de dos interfaces de red del laboratorio, ¿qué tráfico circula por NIC1 y por qué
   NIC2 debe permanecer activa pero **sin dirección IP**?

### Comprueba lo aprendido — Sección M1-A.4 (Recorrido de extremo a extremo)

8. Explica por qué el archivo `admin-openrc.sh` no «guarda el token de sesión» y qué sucede cada
   vez que ejecutas un comando `openstack` tras cargarlo con `source`.
9. Si un usuario lanza una instancia y recibe el error *No valid host was found*, ¿en qué paso del
   flujo de extremo a extremo ocurrió el fallo y qué dos comprobaciones ejecutarías primero?
10. ¿Por qué en versiones modernas de Nova (incluida Gazpacho 2026.1) conviene consultar el
    inventario de recursos en Placement (`osc-placement`) en lugar de depender de
    `openstack hypervisor stats show`?

### Comprueba lo aprendido — Sección M1-A.5 (Modos y herramientas de despliegue)

11. ¿Qué diferencias prácticas justifican empezar por un despliegue todo en uno (Perfil A) pero
    avanzar hacia un despliegue multinodo (Perfiles B o C) antes de presentarse al examen COA?
12. Compara el propósito de **DevStack** frente a **Kolla-Ansible** y explica por qué este curso
    elige Kolla-Ansible.

### Preguntas integradoras — M1 D.1

13. ¿Por qué Keystone se describe como el «punto de entrada obligatorio» de OpenStack y qué ocurre
    si otro servicio no puede validar un token?
14. Describe de extremo a extremo el flujo de creación de una instancia nombrando los servicios que
    intervienen y el orden aproximado en que actúan.
15. Explica las diferencias prácticas entre los planos de red de gestión/túnel (NIC1) y
    proveedor/externa (NIC2) en nuestro laboratorio.
16. ¿Qué es **Placement**, cuándo se separó de Nova y por qué es imprescindible hoy?
17. OpenStack publica dos versiones al año. ¿Por qué es importante registrar qué versión despliegas
    en tu laboratorio (2026.1 Gazpacho) y saber que la versión de referencia del COA (Caracal
    2024.1) es una inferencia?
18. ¿Qué porcentaje del examen COA suman Compute y Networking, y cómo afecta eso a tu planificación
    de estudio?
19. Explica con dos ejemplos concretos por qué «un proyecto de OpenStack no es un servicio
    obligatorio».
