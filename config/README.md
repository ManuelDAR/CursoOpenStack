# Configuraciones de ejemplo

Configuraciones de referencia para el despliegue del laboratorio. **Ningún archivo de este
directorio contiene credenciales reales.**

---

## Estructura prevista

```text
config/
├── kolla/
│   ├── globals.yml.example        ← variables globales de Kolla-Ansible
│   ├── multinode.ini.example      ← inventario de nodos multi-nodo
│   └── passwords.example          ← PLANTILLA: nunca usar con valores reales
├── hyperv/
│   ├── globals.yml.example        ← globals.yml de la etapa Hyper-V (VMs)
│   └── multinode.ini.example      ← inventario multinode de las VMs del lab
├── devstack/
│   └── local.conf.example         ← configuración mínima de DevStack
├── openstack/
│   ├── clouds.yaml.example        ← definición de nube SIN credenciales
│   └── openrc.example             ← variables de entorno SIN valores reales
└── networks/
    └── planos-de-red.example      ← asignación de IP por plano
```

## Reglas obligatorias de credenciales

| Regla | Motivo |
|---|---|
| ❌ Nunca versionar contraseñas reales | El repositorio es público |
| ❌ Nunca versionar `openrc` con valores reales | Contiene credenciales del administrador |
| ❌ Nunca versionar `clouds.yaml` con passwords | Contiene credenciales |
| ❌ Nunca versionar claves privadas SSH | Compromete el acceso a los nodos |
| ✅ Usar archivos `*.example` con placeholders | Sirven de plantilla sin exponer nada |
| ✅ Excluir los archivos reales mediante `.gitignore` | Permiten trabajo local seguro |
| ✅ Usar variables de entorno o un gestor de secretos | Práctica estándar |

## Placeholders utilizados

En todos los ejemplos se usan estos valores de sustitución:

| Placeholder | Significado |
|---|---|
| `<ADMIN_PASSWORD>` | Contraseña de administrador — **nunca escribirla real** |
| `<DB_PASSWORD>` | Contraseña de base de datos |
| `<RABBIT_PASSWORD>` | Contraseña de RabbitMQ |
| `<SERVICE_PASSWORD>` | Contraseña de servicio compartida |
| `172.16.x.x` | Direcciones de ejemplo, no la asignación real |

## Estado

| Archivo | Estado |
|---|---|
| `config/hyperv/globals.yml.example` | 🟦 Propuesto (plantilla E2a para OpenStack 2026.1 Gazpacho con Cinder LVM y ProxySQL) |
| `config/hyperv/multinode.ini.example` | 🟦 Propuesto (plantilla de inventario multinodo 2026.1 para Perfil B) |
| `config/kolla/*`, `config/devstack/*`, `config/openstack/*`, `config/networks/*` | ⏳ Pendientes (se crearán en E2b/E2c/E3) |

> Ninguna plantilla se marca 🟩 Verificado hasta que se despliegue y valide en el entorno real con
> evidencias archivadas en `evidencias/2026.1/`.
