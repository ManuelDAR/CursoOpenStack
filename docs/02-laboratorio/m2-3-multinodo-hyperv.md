# M2-3 · Multinodo sobre Hyper-V (Perfil B: 3 VMs)

> 🟦 **Estado: propuesto.** Despliegue multinodo en **tres máquinas virtuales** (controlador,
> cómputo y almacenamiento, más una cuarta VM de cómputo opcional) que reproduce los roles de los
> nodos físicos con el **mismo formato de inventario `multinode`** que se usará en E3c. Fase
> **E2b/E3b**, sobre **OpenStack 2026.1 Gazpacho** (`stable/2026.1`). Todos los comandos son
> propuestos y cada resultado real debe guardarse en `evidencias/2026.1/`. Consulta los requisitos
> del Perfil B y la tabla de versiones en
> [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261).

> **Reglas de este módulo:** cada comando indica dónde se ejecuta, el usuario y los privilegios. Las
> operaciones destructivas exigen confirmación explícita y plan de reversión.

---

## A.1 Topología del laboratorio multinodo virtual

```text
      ┌───────────────────────┐   ┌───────────────────────┐   ┌───────────────────────┐
      │ VM controller01       │   │ VM compute01          │   │ VM storage01          │
      │ 172.16.10.11          │   │ 172.16.10.12          │   │ 172.16.10.13          │
      │ Keystone, Nova API/   │   │ nova-compute          │   │ cinder-volume         │
      │ cond./sched., Neutron │   │ (contenedor           │   │ (grupo cinder-volume- │
      │ (grupo network: L3,   │   │  nova_libvirt +       │   │  lvm, backend LVM)    │
      │  DHCP, metadata),     │   │  virtlogd)            │   │ VG cinder-volumes     │
      │ Glance, Cinder API,   │   │ OVS agent L2          │   │ (disco adicional)     │
      │ Horizon, MariaDB,     │   │ iscsid                │   │ tgtd / iscsid         │
      │ ProxySQL, HAProxy,    │   │                       │   │                       │
      │ RabbitMQ, Placement   │   │                       │   │ (Swift fuera de Kolla │
      └──────────┬────────────┘   └──────────┬────────────┘   │  en 2026.1; ver M10)  │
                 │ NIC1 → lab-mgmt           │ NIC1 → lab-mgmt└──────────┬────────────┘
                 │ NIC2 → lab-provider       │ NIC2 → lab-provider       │ NIC1 → lab-mgmt
                 └───────────────────────────┴───────────────────────────┘ NIC2 → lab-provider

      ┌──────────────────────────────┐
      │ VM compute02 (opcional)      │  segundo nodo de cómputo: agregados, zonas de
      │ 172.16.10.14                 │  disponibilidad, migración y evacuación
      └──────────────────────────────┘
```

- Las plantillas de inventario y variables viven en `config/hyperv/multinode.ini.example` y
  `config/hyperv/globals.yml.example` (marcadores de sustitución, **sin contraseñas**; utilizan
  `quay.io/openstack.kolla`, etiqueta `2026.1-ubuntu-noble`, `enable_cinder_backend_lvm: true` y
  `enable_cinder_backup: false`; ver Paso 6 de
  [M2-2](m2-2-aio-hyperv.md#paso-6--comprobación-de-imágenes-en-quayio-y-configuración-de-etckollaglobalsyml)).
- **Novedad de inventario Cinder en 2026.1:** en la plantilla oficial `multinode` de Kolla-Ansible
  2026.1, `[cinder-volume]` por defecto hereda de `cinder` (`control`), pero cuando
  `enable_cinder_backend_lvm: true` (sin múltiples *backends*) Kolla coloca `cinder-volume` en el
  grupo **`[cinder-volume-lvm]`**, que hereda de **`storage`** (`storage01`), junto con `[tgtd]`.
  Parte siempre de la plantilla `multinode` incluida en `~/venv-kolla/share/kolla-ansible/ansible/inventory/multinode`.
- La cuarta VM opcional actúa como **segundo nodo de cómputo**, no como alta disponibilidad del
  controlador (Galera y RabbitMQ requieren quórum de tres controladores).

### Higiene obligatoria al clonar VMs para E2b

Si creas `controller01`, `compute01`, `storage01` (y `compute02`) clonando una VM base Ubuntu 24.04
o una imagen cloud ya arrancada, **limpia los identificadores únicos antes de incorporar los clones
a `lab-mgmt`** para evitar colisiones de DHCP/red, claves SSH duplicadas o conflictos de `dbus` y
`cloud-init` (**⛔ PIDE CONFIRMACIÓN AL AUTOR** antes de ejecutar comandos destructivos en el clon):

| Elemento | Qué limpiar en cada VM clonada | Motivo |
|---|---|---|
| **Identificador de máquina (`machine-id`)** | `sudo truncate -s 0 /etc/machine-id` (y comprobar `/var/lib/dbus/machine-id`, normalmente enlace simbólico a `/etc/machine-id`); al arrancar, `systemd-machine-id-setup` genera uno nuevo | Dos nodos con el mismo `machine-id` obtienen el mismo `DUID` en `systemd-networkd` y pueden colisionar en servicios basados en D-Bus |
| **Claves SSH de host** | `sudo rm -f /etc/ssh/ssh_host_*` y regenerar en el primer arranque con `sudo dpkg-reconfigure openssh-server` (o `sudo ssh-keygen -A`) | Cada nodo debe tener identidad criptográfica SSH propia |
| **Estado de `cloud-init`** | `sudo cloud-init clean --logs --seed` (si vas a inyectar un nuevo `seed.iso` por nodo) | Permite que `cloud-init` procese limpiamente el `user-data` y `network-config` propios de cada VM |
| **Nombre de host, `/etc/hosts` e IP de NIC1** | `sudo hostnamectl set-hostname <controller01\|compute01\|storage01\|compute02>`, actualizar `/etc/hosts` y asignar una IP estática distinta en `/etc/netplan/` | Evita duplicidad de IP o nombres en el inventario `multinode` |

## A.2 Inventario `multinode`

> Se ejecuta en: **VM `controller01`** (o un nodo dedicado de despliegue con el `venv` de
> Kolla-Ansible 2026.1) · usuario con `sudo` · elevación interactiva con
> `ANSIBLE_BECOME_ASK_PASS=true` y `prechecks --use-test-images`.

```ini
# config/hyperv/multinode.ini.example (modificar solo las cabeceras sobre la plantilla 2026.1)
[control]
controller01 ansible_host=172.16.10.11 ansible_user=<usuario> ansible_become=true

[network]
controller01

[compute]
compute01 ansible_host=172.16.10.12 ansible_user=<usuario> ansible_become=true
# compute02 ansible_host=172.16.10.14 ansible_user=<usuario> ansible_become=true  # opcional

[storage]
storage01 ansible_host=172.16.10.13 ansible_user=<usuario> ansible_become=true

[monitoring]
```

> 🟦 **Propuesto.** Los grupos de inventario (`control`, `network`, `compute`, `storage`,
> `monitoring`, además de los grupos hijos de 2026.1 como `kolla_toolbox` y `cinder-volume-lvm`)
> provienen de la
> [guía multinodo de Kolla-Ansible 2026.1](https://docs.openstack.org/kolla-ansible/2026.1/user/multinode.html)
> (consultada el 2026-12-26).

## A.3 Qué se aprende en multinodo que no se ve en todo en uno

| Escenario | Qué demuestra |
|---|---|
| Separación de planos por nodo | `network` corre en el controlador, `compute` en los nodos de cómputo y `storage` (`cinder-volume-lvm` + `tgtd`) en el nodo de almacenamiento |
| Caída de `nova-compute` | Instancias en estado incierto, impacto en Placement y flujo de evacuación si existe `compute02` |
| Interrupción de conectividad entre nodos | Fallo de túneles VXLAN o de salida externa; diagnóstico mediante `openstack network agent list` |
| Caída de `cinder-volume` | Volúmenes que quedan en `error` y recuperación del servicio sobre LVM |

## A.4 Ejercicios guiados de diagnóstico (sin solución en el enunciado)

1. Detén `nova-compute` en `compute01` y documenta el efecto en `openstack compute service list`,
   Placement y el lanzamiento de nuevas instancias.
2. Desconecta la interfaz externa (`NIC2`) o interrumpe la ruta de túnel en `compute01` y diagnostica
   qué capa de tráfico falla (tráfico entre instancias frente a IP flotantes).
3. Detén `cinder-volume` en `storage01`, intenta crear un volumen, analiza los registros en
   `/var/log/kolla/cinder/` y recupera el servicio.
4. Repite `ANSIBLE_BECOME_ASK_PASS=true kolla-ansible prechecks -i <inventario> --use-test-images`
   configurando intencionadamente una VIP ya ocupada, interpreta el mensaje de error y corrige la
   configuración.

> Los ejercicios **no incluyen la solución**: debes diagnosticar usando `openstack …`,
> `docker logs …`, `/var/log/kolla/` y `openstack --debug`.

## A.5 Criterios de salida antes de pasar a nodos físicos

- Despliegue **repetible desde cero al menos dos veces** (`deploy` → `destroy` → `deploy` sin pasos
  manuales ocultos).
- Evidencias completas archivadas en `evidencias/2026.1/` (incluida la verificación de KVM anidado
  M2-1-01).
- [Matriz de cobertura del examen](../00-cobertura-examen.md) actualizada.

---

## Referencias

- [Requisitos y versiones](../00-requisitos-y-versiones.md#2-versión--requisitos-gazpacho-20261)
- [Kolla-Ansible 2026.1 — multinode guide](https://docs.openstack.org/kolla-ansible/2026.1/user/multinode.html)

---

**Anterior:** [M2-2 · Todo en uno sobre Hyper-V](m2-2-aio-hyperv.md) ·
**Siguiente:** [M2-4 · Preparación de nodos físicos](m2-4-bare-metal-preparacion.md)
