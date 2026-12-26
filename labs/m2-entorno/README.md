# Laboratorios del módulo M2 (entorno)

> 🟦 **Estado: propuesto.** Subdirectorios por laboratorio del módulo de entorno (M2-1 a M2-5).
> Cada práctica sigue la [plantilla de laboratorio](../README.md) del repositorio.

---

## Estructura

```text
labs/m2-entorno/
├── README.md                                  ← este archivo
├── m2-1-01-verificacion-kvm-anidado/
│   └── README.md                              ← Lab M2-1-01 (puerta bloqueante de E2a)
├── m2-2-01-aio-completo/
│   └── README.md                              ← Lab M2-2-01 (validación completa Perfil A, E2a)
└── (otros laboratorios: m2-3-* multinodo, m2-4-* físicos — pendientes de fases posteriores)
```

## Laboratorios disponibles (Fase E2a)

1. **[Lab M2-1-01 · Verificación de KVM anidado](m2-1-01-verificacion-kvm-anidado/README.md):**
   demuestra `/dev/kvm`, `kvm-ok` y arranque de prueba con aceleración KVM (no TCG) dentro de la VM
   sobre Hyper-V. Sin superarlo no se avanza a M2-2.
2. **[Lab M2-2-01 · Despliegue y validación completa AIO](m2-2-01-aio-completo/README.md):**
   despliega OpenStack 2024.1 Caracal con Cinder y Swift en el Perfil A y valida los siete
   criterios de aceptación de E2a.

## Reglas

- Cada laboratorio termina con **comandos de verificación** y **patrón de salida esperada** (nunca
  salidas inventadas).
- Cada paso destructivo lleva la marca **⛔ PIDE CONFIRMACIÓN AL AUTOR** e incluye un plan de
  reversión.
- Los resultados reales se archivan en [evidencias/m2/](../../evidencias/m2/README.md); mientras no
  existan, el laboratorio permanece como 🟦 Propuesto.
