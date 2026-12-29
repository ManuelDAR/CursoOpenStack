# De Hyper-V a nodos físicos

> 🟦 **Estado: propuesto.** Tabla de diferencias y lista de cambios entre la etapa virtual (Perfiles
> A y B sobre Hyper-V) y la etapa sobre nodos físicos (Perfil C). Sirve para no arrastrar supuestos
> del entorno virtual al hardware físico sin verificarlos.

---

## Tabla «qué cambia»

| Aspecto | Entorno virtual (Hyper-V, Perfiles A y B) | Nodos físicos (Perfil C) |
|---|---|---|
| Extensión de CPU | `svm`/`kvm_amd` (si el host usa AMD) o `vmx`/`kvm_intel` (si el host usa Intel), expuesta por Hyper-V | Nativa del procesador de los nodos físicos (`vmx`/`kvm_intel` o `svm`/`kvm_amd`) |
| Nombres de interfaz | Interfaces virtuales de Hyper-V (`eth0`/`eth1` o `ens*`, comprobar con `ip -br addr`) | Interfaces físicas reales (`eno*`/`ens*`/`enp*`): **actualiza `network_interface` y `neutron_external_interface`** |
| Disco y LVM | Discos virtuales VHDX dedicados | Discos físicos con particionado real y grupo de volúmenes `cinder-volumes` (**con confirmación y plan de reversión**) |
| Rendimiento de KVM | Virtualización anidada (mayor sobrecarga) | Aceleración nativa directa sobre el hardware |
| Red | Conmutadores virtuales (`lab-mgmt` con NAT y `lab-provider` interno) | Conmutadores físicos; el host de laboratorio necesita alcance hacia la red externa (2.ª NIC o ruta controlada) |
| Acceso de bajo nivel | Consola integrada de Hyper-V | Consola física local o interfaz de gestión remota (BMC/IPMI, si el equipo dispone de ella) |
| Soporte de virtualización | KVM dentro de Hyper-V **no está soportado oficialmente por Microsoft** | Sin capa de anidación; KVM nativo en Linux |
| Comprobación de KVM | Obligatorio demostrar `/dev/kvm` y `virt_type=kvm` dentro de la VM (lab M2-1-01) | Verificación directa en el host físico (`kvm-ok`, `/dev/kvm`, `lsmod`) |
| Memoria | Memoria estática asignada a cada VM (sin memoria dinámica) | Memoria física real del nodo, respetando siempre un margen libre para el SO |
| Puntos de retorno | Puntos de control (*checkpoints*) de Hyper-V tomados con la VM apagada | No hay *checkpoints*: la reversión se realiza mediante `kolla-ansible destroy` o reinstalación del nodo |

## Configuraciones que se reutilizan sin cambios estructurales

| Elemento | Estado |
|---|---|
| Estructura del inventario `multinode` (`control`, `network`, `compute`, `storage`, `monitoring`, más `cinder-volume-lvm` en 2026.1) | Se reutiliza; solo cambian los nombres de host y las direcciones IP |
| Estructura de `globals.yml` | Se reutiliza actualizando `network_interface`, `neutron_external_interface` y `kolla_internal_vip_address` |
| Generación de contraseñas (`kolla-genpwd`) y permisos `600` | Se reutiliza generando un archivo `passwords.yml` **completamente nuevo** |
| Ciclo `bootstrap-servers` → `prechecks --use-test-images` → `pull` → `deploy` → `post-deploy` | Se reutiliza íntegro sobre la misma rama `stable/2026.1` (con `ANSIBLE_BECOME_ASK_PASS=true`) |
| Comprobación de KVM (`kvm-ok`, `/dev/kvm`, `lsmod`) | Se reutiliza; el módulo esperado (`kvm_intel` o `kvm_amd`) depende del procesador del nodo |

## Configuraciones que NO debes copiar entre etapas

| Elemento | Motivo |
|---|---|
| `passwords.yml` de la etapa virtual | Genera siempre credenciales nuevas en nodos físicos; nunca reutilices contraseñas entre entornos |
| Nombres de interfaz de las VMs | Las tarjetas físicas tienen nombres distintos (`eno*`, `enp*`, `ens*`) |
| Subredes del entorno NAT de Hyper-V | Los nodos físicos usan el direccionamiento real de tus conmutadores |
| Archivos VHDX y puntos de control | Son propios del hipervisor virtual |
| Supuestos de virtualización anidada | En nodos físicos KVM opera de forma nativa |

---

**Anterior:** [M2-3 · Multinodo sobre Hyper-V](m2-3-multinodo-hyperv.md) ·
**Siguiente:** [M2-4 · Preparación de nodos físicos](m2-4-bare-metal-preparacion.md)
