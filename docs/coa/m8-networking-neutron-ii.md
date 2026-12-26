# M8 · Networking II — Neutron (security groups, floating IPs e interfaces)

> ⏳ **Estado: pendiente de desarrollo.** Se desarrollará en la fase E5.
> **Peso en el examen: 30 % compartido con M7.** Véase [Estado de los documentos](../00-estado-de-los-documentos.md).

---

## Objetivos previstos

Al terminar este módulo debes poder:

1. Crear y gestionar **security groups** y sus reglas, y asignarlos a instancias.
2. Comprender el modelo de seguridad de Neutron (stateful, reglas por puerto, prioridad).
3. Crear, asignar y **desasignar floating IPs**, y comprender el DNAT/SNAT que implican.
4. Gestionar las **interfaces de red** de una instancia (adjuntar, detectar, quitar).
5. Diagnosticar problemas de conectividad: security group bloqueante, falta de floating IP,
   router mal configurado, subred incorrecta.
6. Interpretar la salida de `openstack port list` y su relación con la instancia.

## Conocimientos necesarios

- [M7 · Networking I](m7-networking-neutron-i.md)
- [M5 · Compute I](m5-compute-nova-i.md) (floating IPs y acceso SSH)

## Contenidos del temario de referencia (C-DAC)

> «…create and manage project security groups and rules, assign security group to instance, create
> and manage floating IP addresses, assign floating IP address to instance, detach floating IP
> address from instance.»

## Estructura prevista

| Parte | Contenido |
|---|---|
| **A · Fundamentos** | Security groups como firewall stateful por instancia; modelo de reglas (egress/ingress, ether_type, protocolo, range); floating IPs y su traducción; puertos y sus atributos; *allowed address pairs* |
| **B · Administración práctica** | Creación de security groups y reglas; asignación a instancias; creación y asignación de floating IPs; gestión de interfaces; inspección de puertos |
| **C · Laboratorios** | Lab M8-01 · Security group restrictivo · Lab M8-02 · Floating IP: crear, asignar, desasignar · Lab M8-03 · Múltiples interfaces en una instancia · Lab M8-04 · **Escenario abierto: two-tier con reglas de acceso** |
| **D · Evaluación** | Preguntas teóricas, ejercicios, escenarios de troubleshooting |

## Escenario destacado de este módulo

> **Escenario abierto.** «Despliega una arquitectura de dos niveles: una capa de presentación
> accesible desde fuera por HTTPS y una capa de datos que solo debe aceptar tráfico de la capa de
> presentación. Ninguna instancia de la capa de datos debe ser alcanzable directamente desde el
> exterior.»
>
> No se da el procedimiento. Debes definir las redes, el router, los security groups y las reglas
> necesarias, y justificar cada decisión.

## Conceptos clave que se desarrollarán

| Concepto | Por qué importa |
|---|---|
| **Security group** | Cortafuegos con estado por instancia; su ausencia es la causa más frecuente de pérdida de conectividad |
| **Regla de security group** | Dirección (entrada/salida), protocolo, puerto y rango CIDR |
| **Floating IP** | Traducción DNAT desde la red externa hacia la instancia privada |
| **Puerto (`port`)** | Objeto central de Neutron; toda conexión pasa por un puerto |
| **`allowed_address_pairs`** | Permite que una instancia utilice direcciones IP/MAC adicionales |

> ⚠️ **Alcance de las IP flotantes en el laboratorio.** La red externa vive en NIC2 (aislada). El
> host de laboratorio necesita alcance hacia esa red: en los perfiles virtuales sobre Hyper-V se
> resuelve con la interfaz del host en `lab-provider`; en nodos físicos requiere una segunda
> interfaz conectada al conmutador externo o una ruta equivalente. Consulta
> [Arquitectura del laboratorio](../02-laboratorio/arquitectura-del-lab.md) § 4.

## Progresión de dificultad

Este módulo contiene los primeros **escenarios abiertos** del curso: el objetivo se enuncia, pero
no el procedimiento. Es la preparación directa de los exámenes simulados de M12.