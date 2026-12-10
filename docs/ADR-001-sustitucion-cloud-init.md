# ADR-001: Sustitución de `cloud-init` por `virt-customize`

## Contexto
Durante el despliegue de las máquinas virtuales Debian 13 (Trixie) usando imágenes "cloud", se detectó que el servicio `cloud-init` fallaba al arrancar en el primer inicio. Esto se debe a un bug conocido en Debian 13 (conflicto con `dkms.service`). Como resultado, las VMs arrancaban sin el usuario `debian`, sin las llaves SSH inyectadas y sin configuración de red estática.

## Opciones Consideradas
1. **Depurar `cloud-init`:** Investigar los logs y forzar el reinicio del servicio. (Descartado: Consume tiempo y no garantiza que el bug no vuelva a aparecer en el siguiente arranque).
2. **Configuración manual por consola:** Entrar a cada VM con `virsh console` y configurar a mano. (Descartado: Viola el principio de "Infraestructura como Código" y la idempotencia).

## Decisión
Se decidió utilizar la herramienta **`virt-customize`** (del paquete `libguestfs-tools`) para modificar el disco `.qcow2` *antes* del primer arranque de la VM. Mediante un script, se inyectan el usuario, contraseña, llave SSH, configuración de red (`systemd-networkd`) y se deshabilita `cloud-init` para evitar conflictos.

## Consecuencias
- **Positivas:** El aprovisionamiento es 100% determinista y rápido. Las VMs arrancan listas y con red desde el primer segundo.
- **Negativas:** Se pierde la flexibilidad de `cloud-init` para reconfigurar la VM en caliente. Si se requiere cambiar la red, hay que apagar la VM y volver a ejecutar `virt-customize` (lo cual es aceptable en este laboratorio).
