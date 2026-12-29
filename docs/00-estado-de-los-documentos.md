# Estado de los documentos

Este repositorio distingue de forma explícita entre lo que se ha **diseñado**, lo que se ha
**ejecutado** y lo que se ha **verificado**. Es una práctica de rigor técnico: un procedimiento sin
evidencia real no debe presentarse como probado.

> **Versión activa:** **OpenStack 2026.1 Gazpacho (SLURP)** — en preparación (**instalación nueva**,
> sin despliegue todavía). El intento previo con Caracal 2024.1 está archivado como histórico en
> [CARACAL-2024.1-ESTADO.md](historico/CARACAL-2024.1-ESTADO.md) y en
> [`evidencias/historico/caracal-2024.1/`](../evidencias/historico/caracal-2024.1/README.md).

---

## Clasificación

| Etiqueta | Significado | Qué puede afirmarse |
|---|---|---|
| 📘 **Teoría contrastada** | Contenido teórico verificado contra documentación oficial, **sin ejecución** en laboratorio | «La documentación de \<fuente\> indica…», consultado el \<fecha\> |
| 🟦 **Propuesto** | Diseño documentado, todavía no ejecutado | «Se propone…», «el plan es…» |
| 🟨 **Ejecutado** | Ejecutado en el laboratorio, pendiente de verificación independiente | «Se ejecutó y produjo la salida siguiente…» |
| 🟩 **Verificado** | Ejecutado y con resultado comprobado y documentado | «Se verificó que…» |

**Regla clave:** 🟩 exige **ejecución comprobada**. Los documentos de teoría no pueden marcarse 🟩;
para ellos existe la etiqueta 📘, que cubre la categoría «teoría contrastada con documentación
oficial» y no sustituye a la verificación por ejecución.

Cada documento indica su estado en la cabecera. Los comandos incluidos en un documento 🟦
**Propuesto** no se han ejecutado y sus salidas son patrones ilustrativos, nunca resultados reales.

---

## Estado actual del repositorio

| Documento | Estado | Notas |
|---|---|---|
| `README.md` | 📘 Teoría contrastada | Enlaces y versión activa (**2026.1 Gazpacho**, instalación nueva) actualizados |
| `docs/00-requisitos-y-versiones.md` | 🟦 Propuesto | Matriz única «Versión ↔ requisitos» (2026.1 Gazpacho) y perfiles genéricos; pendientes en §9 |
| `docs/00-cobertura-examen.md` | 🟦 Propuesto | Matriz de cobertura oficial del COA alineada al laboratorio 2026.1; huecos marcados |
| `docs/01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md` | 📘 Teoría contrastada | Teoría ampliada (NIST SP 800-145, modelos y conceptos base); sin ejecución de laboratorio |
| `docs/01-fundamentos/m1-vision-general-de-openstack.md` | 📘 Teoría contrastada | Teoría ampliada (historia, gobernanza, equivalencias, recorrido llano y arquitectura 2026.1) |
| `docs/01-fundamentos/glosario.md` | 📘 Teoría contrastada | Glosario alfabético con más de 60 términos enlazados a su explicación |
| `docs/02-laboratorio/arquitectura-del-lab.md` | 🟦 Propuesto | Diseño genérico de perfiles, red, almacenamiento (Cinder LVM) y seguridad para 2026.1 |
| `docs/02-laboratorio/m2-1-host-hyperv.md` | 🟩 Verificado | Host Hyper-V, redes, VM Ubuntu 24.04.5 LTS y Lab M2-1-01 verificados (2026-12-27); checkpoint apagado antes de M2-2 |
| `docs/02-laboratorio/m2-2-aio-hyperv.md` | 🟦 Propuesto | Despliegue todo en uno de OpenStack 2026.1 Gazpacho con Kolla-Ansible `22.x` en Ubuntu 24.04 |
| `labs/m2-entorno/m2-1-01-verificacion-kvm-anidado/` | 🟩 Verificado | KVM anidado y arranque QEMU `-accel kvm` (`info kvm: enabled`) verificados el 2026-12-27 en Ubuntu 24.04.5 LTS |
| `labs/m2-entorno/m2-2-01-aio-completo/` | 🟦 Propuesto | Laboratorio integrador de los 6 criterios E2a en 2026.1 (sin despliegue todavía) |
| `evidencias/2026.1/README.md` | 🟨 Ejecutado | 4 evidencias verificadas (M2-1 completo y Lab M2-1-01); M2-2 pendiente |
| `docs/historico/CARACAL-2024.1-ESTADO.md` | 📚 Histórico | Diagnóstico y motivos del archivo de Caracal 2024.1 (evidencias en `evidencias/historico/caracal-2024.1/`) |
| `docs/02-laboratorio/m2-3-multinodo-hyperv.md` | 🟦 Propuesto | Despliegue multinodo 2026.1 en VMs (Perfil B) |
| `docs/02-laboratorio/m2-4-bare-metal-preparacion.md` | 🟦 Propuesto | Preparación de nodos físicos (Perfil C, E2c) |
| `docs/02-laboratorio/m2-5-despliegue-bare-metal.md` | 🟦 Propuesto | Despliegue final 2026.1 en nodos físicos (E3c) |
| `docs/02-laboratorio/de-hyperv-a-bare-metal.md` | 🟦 Propuesto | Tabla de diferencias entre entorno virtual Hyper-V y nodos físicos |
| `docs/coa/*` | 🟦 Propuesto | Plantillas de hoja de ruta de los módulos M3–M12 actualizadas a 2026.1 |
| `docs/referencias/referencias-oficiales.md` | 📘 Teoría contrastada | Enlaces oficiales `/2026.1/` consultados con fecha |
| `docs/referencias/mirantis-vs-coa.md` | 📘 Teoría contrastada | Cruce entre temarios Mirantis (evidencia complementaria) y tareas oficiales del COA |
| `CONTRIBUTING.md` | 📘 Teoría contrastada | Convenciones del repositorio |
| `exams/cuestionarios/*` | 🟦 Propuesto | Cuestionarios con solucionario separado y rúbrica |

---

## Lo que todavía NO se ha hecho

Para que no existan expectativas incorrectas sobre el estado del proyecto:

- ❌ No se ha desplegado todavía **OpenStack 2026.1 Gazpacho** (M2-1 y Lab M2-1-01 están
  verificados en `evidencias/2026.1/`; M2-2 es el siguiente paso tras tomar punto de control en frío).
- ❌ No se ha ejecutado todavía ningún laboratorio de administración COA (M3–M12) ni ningún
  despliegue sobre nodos físicos (Perfil C).
- ❌ No se ha modificado la configuración de BIOS/UEFI desde este repositorio.
- ⚠️ La versión evaluada en el examen COA (2024.1 Caracal) está **inferida** con evidencia
  indirecta (consulta enviada a OpenInfra el 2026-12-20, sin respuesta a la fecha); el laboratorio
  trabaja sobre **2026.1 Gazpacho** (*Maintained* SLURP) por disponibilidad de imágenes oficiales.

---

## Política de actualización

1. Todo comando ejecutado en el laboratorio se acompaña de su **salida real**, la **fecha** y el
   **nodo** donde se ejecutó.
2. Cada evidencia activa de 2026.1 se guarda en `evidencias/2026.1/` con un nombre ISO descriptivo
   y se enlaza desde el documento correspondiente.
3. Si un procedimiento propuesto no funciona como se esperaba, **documenta la incidencia** y no la
   ocultes.
4. Las versiones declaradas y las reales se registran en el
   [registro de versiones](00-requisitos-y-versiones.md#8-registro-de-versiones-openstack-20261-gazpacho).
5. Los datos no verificables se registran en
   [Pendientes y suposiciones](00-requisitos-y-versiones.md#9-pendientes-y-suposiciones) con la
   marca ⚠️; no rellenes huecos con suposiciones.
