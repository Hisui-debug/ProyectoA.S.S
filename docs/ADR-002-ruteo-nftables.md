# ADR-002: Ruteo entre redes libvirt mediante `nftables`

## Contexto
La plataforma se diseñó con redes NAT separadas por sede (`hq-servidores` en 10.10.1.0/24, `ben-coa` en 10.10.17.0/24, etc.). El servidor Zabbix (`10.10.1.20`) necesita monitorear a los agentes en las otras redes. Por defecto, libvirt añade reglas en `nftables` (cadenas `LIBVIRT_FWI` y `LIBVIRT_FWO`) que bloquean el tráfico entre diferentes bridges (interfaces virtuales) por motivos de seguridad. Además, el tráfico sufre NAT, por lo que el agente Zabbix ve las conexiones entrantes desde la IP de la puerta de enlace (`10.10.17.1` o `10.10.49.1`) en lugar de la IP del servidor (`10.10.1.20`).

## Opciones Consideradas
1. **Modo Bridge (Bridge Networking):** Conectar las VMs directamente a la red física. (Descartado: El host usa WiFi, lo que complica el bridging, y además se necesitarían IPs públicas/ruteables, rompiendo el aislamiento del laboratorio).
2. **Túneles VPN (Tailscale/Wireguard):** (Descartado: Añade una sobrecarga innecesaria de configuración y recursos para un entorno local).

## Decisión
Se implementó un script (`libvirt-routing.sh`) que se ejecuta como un servicio de `systemd` después de que libvirt arranque. Este script inserta reglas `accept` al principio de la cadena `FORWARD` de `nftables` para permitir explícitamente el tráfico entre los bridges `virbr-*`. Adicionalmente, en la configuración de los agentes Zabbix, se agregó la IP de la puerta de enlace local a la lista de `Server=` permitidos para evitar que el agente rechace las conexiones.

## Consecuencias
- **Positivas:** Permite el monitoreo centralizado y la comunicación entre servicios (ej. la tienda hacia el AD) sin comprometer el aislamiento de la red externa.
- **Negativas:** El host KVM actúa como router. Se debe mantener el script y garantizar su ejecución (idempotencia) en cada arranque del host.
