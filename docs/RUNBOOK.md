# Runbook de Recuperación ante Desastres (DR)

## Escenario
Pérdida total del host físico `hq-xal-hv01` o falla catastrófica del hipervisor.
**Objetivo de Tiempo de Recuperación (RTO):** 45 minutos.

## Prerrequisitos
- Un equipo de respaldo con Debian 13 instalado.
- Disco USB con los respaldos de los archivos `.qcow2` y la configuración de libvirt.
- Repositorio `raiz-eNN` clonado en el nuevo equipo.

## Procedimiento de Recuperación

### Fase 1: Preparación del Host (10 minutos)
1. Instalar KVM y herramientas necesarias:
   ```bash
   sudo apt update && sudo apt install -y qemu-kvm libvirt-daemon-system virtinst libguestfs-tools nftables
