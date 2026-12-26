# M5 · Compute I — Nova (flavors, instancias, SSH y consolas)

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E4.
> **Peso en el examen: 35 % compartido con M6.** Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Explicar la arquitectura de Nova y su relación con el hipervisor a través de libvirt.
2. Crear, listar, modificar y eliminar **flavors**, tanto definidos por el proveedor como a nivel de proyecto.
3. Generar y gestionar **pares de claves SSH** para el acceso a instancias.
4. Lanzar instancias con imagen, flavor, red y clave SSH, y gestionar su ciclo de vida.
5. Acceder a una instancia mediante SSH usando clave privada.
6. Configurar una instancia con **floating IP** para el acceso desde fuera.
7. Usar las **consolas** de instancia (VNC/SPICE) para diagnóstico cuando SSH no funciona.
8. Interpretar los estados de una instancia y su transición entre ellos.

## Conocimientos necesarios

- [M3 · APIs, Horizon y CLI](m3-apis-horizon-cli.md)
- [M4 · Identity (Keystone)](m4-identity-keystone.md)
- [M0 · Fundamentos de virtualización](../01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md) § A.3 (KVM, QEMU, libvirt)
- [M1 · Visión general](../01-fundamentos/m1-vision-general-de-openstack.md) § A.4 (workflow de creación)

## Contenidos del temario de referencia (C-DAC)

> «Create and manage flavors, create and manage compute instances, generate and manage SSH keys for
> use when connecting to instances, access an instance using an SSH key, configure an instance with
> a floating IP address, create instances with security groups, manage Nova host consoles, manage
> instance snapshots, manage instance quotas.»

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Arquitectura de Nova (api, conductor, scheduler, compute); roles de los servicios; relación con Placement y con libvirt; ciclo de vida de una instancia; estados y transiciones |
| **B · Administración práctica** | Flavors (crear, gestionar, extra-specs); claves SSH; lanzamiento de instancias; acceso SSH; consolas; cuotas |
| **C · Laboratorios** | Lab M5-01 · Flavor personalizado · Lab M5-02 · Par de claves SSH · Lab M5-03 · Lanzamiento y acceso · Lab M5-04 · Consola VNC · Lab M5-05 · Ciclo de vida completo |
| **D · Evaluación** | Preguntas teóricas, ejercicios, escenario: «instancia no responde por SSH» |

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa |
|---|---|
| **Flavor** | Define la capacidad de la instancia; su gestión es dominio explícito del examen |
| **Extra-specs** | Permite afinar el scheduling (hw:cpu_policy, aggregate instance target) |
| **Clave SSH** | Inyectada en la instancia por cloud-init; sin ella no hay acceso |
| **Floating IP** | Único modo de alcanzar una instancia privada desde fuera |
| **Consola** | Alternativa a SSH; esencial para diagnóstico cuando la red falla |
| **Cuotas** | Limitan recursos por proyecto; su agotamiento bloquea lanzamientos |

## Progresión de dificultad

Este módulo comienza con laboratorios **guiados** (paso a paso) y termina con escenarios
**semiguías**, preparando los escenarios abiertos de M6 y M12.