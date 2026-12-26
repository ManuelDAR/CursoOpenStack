# OpenStack Integrator — nivel intermedio (hoja de ruta)

> 📋 **Estado: reservado, sin desarrollar.** Este nivel queda previsto en la arquitectura documental
> del repositorio como ampliación posterior a la certificación COA.

---

## Origen y alcance

El bloque parte de los temas intermedios del programa formativo *OpenStack Integrator* (C-DAC) y
incorpora además los servicios de operación presentes en cursos externos de administración (como
Mirantis OS220/OS250) que **no forman parte de los dominios oficiales del examen COA**: **Heat**,
**Octavia** y **Ceilometer/Aodh** (ver [Mirantis frente al examen COA](../referencias/mirantis-vs-coa.md)).

## Temario previsto

| Bloque | Contenidos |
|---|---|
| **Todos los contenidos de COA** | Base obligatoria |
| **Gestión de la nube** | Operación del servicio como plataforma |
| **Orquestación** | Plantillas declarativas y pilas con **Heat** |
| **Balanceo de carga como servicio** | Balanceadores, oyentes, grupos de servidores y comprobaciones de salud con **Octavia** |
| **Telemetría y alarmas** | Recolección de métricas con **Ceilometer** y disparo de alarmas con **Aodh** |
| **Mantenimiento y actualizaciones** | Ciclo de vida y actualización entre versiones |
| **Diagnóstico avanzado** | Resolución de incidencias multinodo |
| **Acuerdos de nivel de servicio (SLA)** | Disponibilidad, objetivos de recuperación y seguimiento |
| **Herramientas de seguridad** | Gestión de secretos y endurecimiento |
| **Contenedores** | Operación de contenedores en OpenStack |

## Servicios de OpenStack implicados

| Servicio | Función | Procedencia en la hoja de ruta |
|---|---|---|
| **Heat** | Orquestación declarativa de recursos | C-DAC y Mirantis OS220 (fuera de COA) |
| **Octavia** | Balanceo de carga como servicio (*LBaaS*) | Mirantis OS220 (fuera de COA) |
| **Ceilometer / Aodh** | Telemetría, medición y motor de alarmas | Mirantis OS220 (fuera de COA) |
| **Zun** | Contenedores como servicio | C-DAC |
| **Magnum** | Clústeres de Kubernetes como servicio | C-DAC |
| **CloudKitty / Watcher** | Tarificación y optimización de recursos | C-DAC |
| **Barbican** | Almacén de claves y secretos | C-DAC |
| **Masakari** | Alta disponibilidad de instancias | C-DAC |
| **Zaqar** | Mensajería | C-DAC (activo en Project Navigator, 2026-12-22) |

> **Nota sobre proyectos retirados (Project Navigator, 2026-12-22):** **Senlin** y **Monasca**,
> que aparecían en versiones antiguas del temario C-DAC, fueron retirados y ya no figuran como
> componentes activos; quedan excluidos de esta hoja de ruta.

## Relación con el nivel COA

Este nivel **no se evalúa en el examen COA**. Verificamos en
[openstack.org/coa/requirements](https://www.openstack.org/coa/requirements/) (consultada el
2026-12-22) que Heat, Octavia y Ceilometer/Aodh no aparecen en ninguno de los seis dominios
oficiales. Por eso se reservan aquí y no se mezclan con el núcleo del COA.

## Estado de desarrollo

| Elemento | Estado |
|---|---|
| Documentación teórica | ⏳ Pendiente |
| Laboratorios | ⏳ Pendiente |
| Evaluaciones | ⏳ Pendiente |
| Requisitos de infraestructura | ⏳ Por definir — requiere recursos adicionales respecto al laboratorio COA (alta disponibilidad de controladores exige al menos tres controladores) |

## Criterios para iniciar este nivel

1. Haber completado y verificado todos los módulos COA (M0–M12).
2. Haber ejecutado al menos un examen simulado completo.
3. Disponer de capacidad suficiente en el laboratorio para habilitar servicios opcionales como
   Heat, Octavia y Ceilometer/Aodh sin agotar la memoria de los nodos.
