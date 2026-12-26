# Lab M2-2-01 · Despliegue y validación completa AIO (Perfil A · Fase E2a)

> 🟨 **Estado: ejecución en curso (Pasos 1–7 parcialmente archivados; Paso 7.5 y Pasos 8–10
> propuestos).** Laboratorio integrador de cierre de la fase **E2a** asociado a
> [M2-2 · OpenStack todo en uno sobre Hyper-V](../../../docs/02-laboratorio/m2-2-aio-hyperv.md).
> Valida todos los servicios núcleo de **OpenStack 2024.1 Caracal** (incluidos **Cinder** y
> **Swift**) y genera las evidencias exigidas por los siete criterios de aceptación de E2a en
> [evidencias/m2/](../../../evidencias/m2/README.md).

| Campo | Descripción |
|---|---|
| **Objetivo** | Desplegar OpenStack 2024.1 Caracal todo en uno con Kolla-Ansible (`unmaintained/2024.1`), verificar todos los servicios activos y validar de extremo a extremo Keystone, Glance, Neutron, Nova (SSH por IP flotante desde Windows), Cinder y Swift |
| **Conocimientos necesarios** | [M0](../../../docs/01-fundamentos/m0-fundamentos-cloud-y-virtualizacion.md), [M1](../../../docs/01-fundamentos/m1-vision-general-de-openstack.md), [M2-1](../../../docs/02-laboratorio/m2-1-host-hyperv.md) y [M2-2](../../../docs/02-laboratorio/m2-2-aio-hyperv.md) |
| **Requisitos** | 1) Haber superado las dos partes de [Lab M2-1-01](../m2-1-01-verificacion-kvm-anidado/README.md) (kernel KVM + arranque QEMU con `-accel kvm`). 2) VM Perfil A (2 NIC: `lab-mgmt` con IP `<IP_VM>` —p. ej. `172.16.10.2`— y `lab-provider` sin IPv4; disco SO + disco Cinder + 3 discos dedicados para Swift con 3 réplicas). 3) `chrony` estabilizado (con *Time Synchronization* / *Sincronización de hora* de Hyper-V desactivado). |
| **Arquitectura** | Un único nodo virtual (`lab-aio`, Perfil A, sobre host de laboratorio Intel o AMD) ejecutando todos los contenedores de Kolla-Ansible desde el registro confirmado en el Paso 6, conectado a `lab-mgmt` (`172.16.10.0/24` con NAT) y `lab-provider` (`172.16.30.0/24` sin NAT) |
| **Procedimiento** | 1. Crear `venv`, instalar `ansible-core`, `kolla-ansible` (`unmaintained/2024.1`) y `python-openstackclient` (Paso 4). 2. Preparar VG `cinder-volumes` y discos XFS `KOLLA_SWIFT_DATA` (**⛔ confirmación explícita**, Paso 5). 3. Comprobar registros `quay.io/openstack.kolla` y `docker.io/kolla`, configurar `/etc/kolla/globals.yml` y `passwords.yml` (`chmod 600`) (Pasos 6–7). 4. Ejecutar preflight [`scripts/03-preflight-kolla.sh`](../../../scripts/03-preflight-kolla.sh) (`--phase pre`), lanzar `bootstrap-servers` con `EXTRA_OPTS="--ask-become-pass"`, repetir preflight (`--phase post`) y contenedor mínimo `--network none` (Pasos 7.5 y 8.1). 5. Generar/rebalancear anillos de Swift derivando `STORAGE_IP` de `network_interface`, lanzar `prechecks`, `pull`, checkpoint con VM apagada (**⛔ confirmación**), `deploy` y `post-deploy` (Pasos 8.2–8.4). 6. Verificar servicios, puertos y los 7 criterios de aceptación (Pasos 9–10). 7. Archivar las evidencias limpias en `evidencias/m2/`. |
| **Resultado esperado** | Los siete criterios de aceptación de E2a demostrados con evidencias reales en `evidencias/m2/` |
| **Comprobaciones** | Consulta las secciones de cierre y la tabla de evidencias más abajo |
| **Problemas frecuentes** | Consulta las tablas de diagnóstico de [M2-2 · Paso 7.5](../../../docs/02-laboratorio/m2-2-aio-hyperv.md#tabla-de-diagnóstico-del-preflight-dbus-y-docker) y [M2-2 · Diagnóstico rápido](../../../docs/02-laboratorio/m2-2-aio-hyperv.md#diagnóstico-rápido-de-incidencias-frecuentes-e2a) |

---

## Procedimiento y secuencia de cierre (🟦 Propuesto)

Para evitar duplicar bloques extensos de comandos, sigue la secuencia exacta en
[M2-2 · OpenStack todo en uno sobre Hyper-V](../../../docs/02-laboratorio/m2-2-aio-hyperv.md):

1. **Verificación de registros y preflight (Pasos 6 y 7.5):** archiva primero la prueba de
   registros (`<AAAA-MM-DD>_m2-2-paso6_registro-imagenes_lab-aio.md`) y ejecuta
   `./scripts/03-preflight-kolla.sh --phase pre --node lab-aio`.
2. **Despliegue con elevación interactiva de `sudo` (Paso 8):** usa siempre
   `EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one <subcomando>` en
   `bootstrap-servers`, `prechecks`, `pull`, `deploy` y `post-deploy` (validando `--phase post` y
   `sudo docker run --rm --network none hello-world` entre `bootstrap-servers` y `prechecks`).
3. **Verificación de servicios y puertos de escucha (M2-2 Paso 9):** comprueba los 7 servicios,
   `nova_libvirt`, Horizon y `ss -tulpn` (usando `openstack token issue -c expires -c project_id -c user_id`
   para no exponer el campo `id` del token en evidencias).
4. **Pruebas funcionales de los seis dominios COA (M2-2 Paso 10):**
   - **Keystone:** proyecto `lab-proyecto`, usuario `lab-usuario` con rol `member` y
     `openstack role assignment list --project lab-proyecto --names`.
   - **Glance:** imagen `cirros-0.6.2` (`qcow2`, pública) en estado `active`.
   - **Neutron + Nova (SSH desde Windows):** red externa plana `ext-net` (`physnet1`), red privada
     `priv-net`, enrutador `lab-router`, *flavor* `m1.tiny`, par de claves `lab-key`, reglas ICMP +
     TCP 22, instancia `vm-prueba` e IP flotante alcanzable por SSH desde PowerShell en Windows.
   - **Cinder:** volumen `vol-prueba` (1 GB) adjuntado, formateado (`ext4`) y montado en `/mnt`
     dentro de la instancia.
   - **Swift:** contenedor `lab-container`, subida, descarga y comprobación de integridad con `diff`
     o `sha256sum`.

---

## Patrón de resultados esperados (criterios de aceptación E2a)

| Criterio | Comprobación mínima esperada | Archivo de evidencia (`evidencias/m2/`) |
|---|---|---|
| 1. KVM anidado + arranque QEMU | Kernel/KVM ([`2026-12-23_m2-1-01_kvm-anidado_lab-aio.md`](../../../evidencias/m2/2026-12-23_m2-1-01_kvm-anidado_lab-aio.md)) + arranque CirrOS con `-accel kvm` e `info kvm` → `enabled` | `AAAA-MM-DD_m2-1-01_arranque-qemu-kvm_lab-aio.md` |
| 2. Servicios y catálogo | Todos los servicios `up`/`enabled` y endpoints presentes; puertos en red privada | `AAAA-MM-DD_m2-2-01_servicios-y-catalogo_lab-aio.md` |
| 3. SSH por IP flotante desde Windows | Sesión SSH abierta a `cirros@172.16.30.<X>` desde PowerShell | `AAAA-MM-DD_m2-2-01_ssh-floating-ip_host-windows.md` |
| 4. Volumen Cinder montado | Volumen `in-use` y `df -h /mnt` dentro de la instancia | `AAAA-MM-DD_m2-2-01_cinder-volumen_lab-aio.md` |
| 5. Contenedor y objeto Swift | `openstack object create` + `openstack object save` + verificación idéntica | `AAAA-MM-DD_m2-2-01_swift-objeto_lab-aio.md` |
| 6. Imagen en Glance | `cirros-0.6.2` en estado `active` | `AAAA-MM-DD_m2-2-01_glance-imagen_lab-aio.md` |
| 7. Proyecto y usuario Keystone | `lab-proyecto` y `lab-usuario` con rol `member` | `AAAA-MM-DD_m2-2-01_keystone-rol_lab-aio.md` |

## Reversión y limpieza

> **⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de destruir el entorno.

- En la VM Linux: `EXTRA_OPTS="--ask-become-pass" kolla-ansible -i ~/all-in-one destroy --yes-i-really-really-mean-it`.
- En el host Windows (VM apagada): `Restore-VMSnapshot -VMName "<nombre-vm-en-hyperv>" -Name "antes-de-deploy"`.

> **Seguridad de evidencias:** antes de versionar cualquier evidencia en Git, revisa que no
> contenga contraseñas, tokens, claves privadas, correos personales, modelo exacto de equipo/CPU ni
> direcciones IP públicas.
