# Estado de los documentos

Este repositorio distingue de forma explícita entre lo que se ha **diseñado**, lo que se ha
**ejecutado** y lo que se ha **verificado**. Es una práctica de rigor técnico: un procedimiento sin
evidencia real no debe presentarse como probado.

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
| `README.md` | 📘 Teoría contrastada | Enlaces y versión objetivo (2024.1 Caracal) actualizados |
| `docs/00-requisitos-y-versiones.md` | 🟦 Propuesto | Matriz única «Versión ↔ requisitos» (2024.1 Caracal) y perfiles genéricos; pendientes en §9 |
| `docs/00-cobertura-examen.md` | 🟦 Propuesto | Matriz de cobertura oficial del COA; huecos marcados |
| `docs/01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md` | 📘 Teoría contrastada | Teoría ampliada (NIST SP 800-145, modelos y conceptos base); sin ejecución de laboratorio |
| `docs/01-fundamentos/m1-vision-general-de-openstack.md` | 📘 Teoría contrastada | Teoría ampliada (historia, gobernanza, equivalencias, recorrido llano y arquitectura) |
| `docs/01-fundamentos/glosario.md` | 📘 Teoría contrastada | Glosario alfabético con más de 60 términos enlazados a su explicación |
| `docs/02-laboratorio/arquitectura-del-lab.md` | 🟦 Propuesto | Diseño genérico de perfiles, red, almacenamiento y seguridad |
| `docs/02-laboratorio/m2-1-host-hyperv.md` | 🟨 Ejecutado (parcial) | Verificación del host y de la VM archivadas en `evidencias/m2/`; faltan capturas de switches/NAT y salida directa |
| `docs/02-laboratorio/m2-2-aio-hyperv.md` | 🟨 Ejecutado (parcial) | Pasos 1–7 parcialmente archivados; Paso 7.5 (`dbus`/`docker`) y Pasos 8–10 propuestos |
| `labs/m2-entorno/m2-1-01-verificacion-kvm-anidado/` | 🟨 Ejecutado (parcial) | Kernel y `/dev/kvm` archivados; pendiente prueba activa de arranque QEMU con `-accel kvm` |
| `labs/m2-entorno/m2-2-01-aio-completo/` | 🟨 Ejecutado (parcial) | Laboratorio integrador de los 7 criterios E2a (en curso; despliegue pendiente) |
| `evidencias/m2/README.md` | 🟨 Ejecutado (parcial) | Índice de evidencias ISO archivadas (M2-1 y M2-2 Pasos 1–7), retroactivas y pendientes |
| `docs/02-laboratorio/m2-3-multinodo-hyperv.md` | 🟦 Propuesto | Despliegue multinodo en VMs (Perfil B) |
| `docs/02-laboratorio/m2-4-bare-metal-preparacion.md` | 🟦 Propuesto | Preparación de nodos físicos (Perfil C, E2c) |
| `docs/02-laboratorio/m2-5-despliegue-bare-metal.md` | 🟦 Propuesto | Despliegue final en nodos físicos (E3c) |
| `docs/02-laboratorio/de-hyperv-a-bare-metal.md` | 🟦 Propuesto | Tabla de diferencias entre entorno virtual Hyper-V y nodos físicos |
| `docs/coa/*` | 🟦 Propuesto | Plantillas de hoja de ruta de los módulos M3–M12 |
| `docs/referencias/referencias-oficiales.md` | 📘 Teoría contrastada | Enlaces oficiales consultados con fecha |
| `docs/referencias/mirantis-vs-coa.md` | 📘 Teoría contrastada | Cruce entre temarios Mirantis (evidencia complementaria) y tareas oficiales del COA |
| `CONTRIBUTING.md` | 📘 Teoría contrastada | Convenciones del repositorio |
| `exams/cuestionarios/*` | 🟦 Propuesto | Cuestionarios con solucionario separado y rúbrica |

---

## Lo que todavía NO se ha hecho

Para que no existan expectativas incorrectas sobre el estado del proyecto:

- ❌ No se ha desplegado todavía OpenStack 2024.1 Caracal (`bootstrap-servers`, `prechecks`,
  `pull`, `deploy` y `post-deploy` siguen pendientes en E2a).
- ❌ No se ha ejecutado todavía la prueba activa de arranque QEMU con `-accel kvm` en Lab M2-1-01.
- ❌ No se ha ejecutado todavía ningún laboratorio de administración COA (M3–M12) ni ningún
  despliegue sobre nodos físicos (Perfil C).
- ❌ No se ha modificado la configuración de BIOS/UEFI desde este repositorio.
- ⚠️ La versión evaluada en el examen COA (2024.1 Caracal) está **inferida** con evidencia
  indirecta (consulta enviada a OpenInfra el 2026-12-20, sin respuesta a la fecha).

---

## Política de actualización

1. Todo comando ejecutado en el laboratorio se acompaña de su **salida real**, la **fecha** y el
   **nodo** donde se ejecutó.
2. Cada evidencia se guarda en `evidencias/` con un nombre descriptivo y se enlaza desde el
   documento correspondiente.
3. Si un procedimiento propuesto no funciona como se esperaba, **documenta la incidencia** y no la
   ocultes.
4. Las versiones declaradas y las reales se registran en el
   [registro de versiones](00-requisitos-y-versiones.md#8-registro-de-versiones).
5. Los datos no verificables se registran en
   [Pendientes y suposiciones](00-requisitos-y-versiones.md#9-pendientes-y-suposiciones) con la
   marca ⚠️; no rellenes huecos con suposiciones.
