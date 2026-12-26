# Plantilla de pull request

## Tipo de cambio

- [ ] Documentación (teoría, guía, referencia)
- [ ] Laboratorio / procedimiento ejecutado
- [ ] Script / configuración
- [ ] Corrección de contenido (revisión)

## Checklist

- [ ] **He ejecutado y adjuntado evidencia** (solo para cambios que tocan procedimientos del
      laboratorio: command, salida real, fecha y nodo en `evidencias/`)
- [ ] Los comandos nuevos están marcados 🟦 Propuesto hasta que exista evidencia
- [ ] Los documentos de teoría no se marcan 🟩 Verificado (usan 📘 Teoría contrastada)
- [ ] No se versionaron credenciales, `openrc`, `passwords.yml` ni claves
- [ ] Las referencias incluyen URL y fecha de consulta
- [ ] Los datos no verificables están en [Pendientes y suposiciones](../docs/00-requisitos-y-versiones.md)
- [ ] `markdownlint`, `lychee`, `shellcheck` y `codespell` en verde (CI)

## Notas para el revisor

<!-- Qué cambia, por qué, y qué evidencia lo respalda -->