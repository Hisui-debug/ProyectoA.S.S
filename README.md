# Proyecto Integrador ASS - Plataforma KVM Litoral Café

Este repositorio contiene la Infraestructura como Código (IaC) para el despliegue de la plataforma del **Grupo Litoral Cafe S.A. de C.V.**, pasando de un modelo de cuatro cajas a una plataforma virtualizada centralizada.

## Arquitectura Desplegada
- **Host Físico**: `hq-xal-hv01` (Debian 13 Trixie) con KVM/libvirt.
- **Redes Virtuales (NAT)**:
  - `hq-servidores`: 10.10.1.0/24 (Monitoreo)
  - `ben-coa-servidores`: 10.10.17.0/24 (Correo)
  - `ben-cor-servidores`: 10.10.49.0/24 (Directorio)
  - `nube-app`: 10.20.1.0/24 (Tienda)
- **Máquinas Virtuales**:
  - `hq-xal-mon01` (10.10.1.20): Zabbix Server 7.0.
  - `ben-coa-mail01` (10.10.17.10): Postfix, Dovecot, OpenDKIM.
  - `nube-app01` (10.20.1.10): Docker (Tienda).
  - `ben-cor-dc01` (10.10.49.10): Windows Server 2025 (AD DS).

## Decisiones de Arquitectura (ADRs)
1. **Uso de `virt-customize` en lugar de `cloud-init`**: La imagen cloud de Debian 13 presenta un bug conocido (conflicto con `dkms`) donde `cloud-init` falla al arrancar. Se optó por inyectar configuración (usuario, red, SSH) directamente en el disco antes del primer arranque.
2. **Ruteo `nftables` en el host**: Las reglas por defecto de libvirt bloquean el tráfico entre bridges (ej. Zabbix en `hq` hacia agentes en `ben-coa`). Se implementó un script (`libvirt-routing.sh`) y un servicio systemd para abrir los puertos entre subredes.
3. **Docker No-Root**: La tienda se ejecuta con el usuario `10001:10001` y Nginx escucha en el puerto `8080` (redirigido al 80 del host) para evitar privilegios de root.

## Requisitos Previos
- Host con Debian 13 y KVM instalado.
- Imagen base de Debian 13 (`debian-13-generic-amd64.qcow2`) en `/var/lib/libvirt/images/`.
- ISO de Windows Server 2025 (para aprovisionamiento manual del DC).
- Llave SSH pública en `~/.ssh/id_ed25519.pub`.

## Uso Rápido (Makefile)
- `make deploy`: Crea las redes, las VMs de Linux y configura el ruteo.
- `make destroy`: Destruye todas las VMs y redes (no borra los discos base).
- `make test`: Prueba conectividad a los servicios principales.
