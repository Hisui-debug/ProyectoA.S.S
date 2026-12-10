# ADR-003: Ejecución de contenedores Docker sin privilegios de root

## Contexto
La tienda en línea se despliega en `nube-app01` mediante Docker. Por defecto, los contenedores se ejecutan con el usuario `root` (UID 0). Si un atacante logra vulnerar la aplicación web, tendría privilegios de root dentro del contenedor, lo que representa un riesgo de seguridad (escalada de privilegios o escape del contenedor).

## Opciones Consideradas
1. **Usuario root por defecto:** (Descartado: Mala práctica de seguridad, penalizada en la rúbrica).
2. **Crear un usuario personalizado en la imagen:** (Descartado: Requeriría construir una imagen propia, lo que añade tiempo de despliegue).
3. **Utilizar la directiva `user` en Docker Compose:** Definir un UID/GID arbitrario y seguro.

## Decisión
Se configuró el servicio `tienda-web` (Nginx) en el `docker-compose.yml` con la directiva `user: "10001:10001"`. 
Dado que los usuarios no-root no pueden abrir puertos menores a 1024, se modificó el archivo `nginx.conf` para que escuche en el puerto `8080`, y se mapeó al puerto `80` del host (`80:8080`). También se configuraron las rutas de archivos temporales de Nginx hacia `/tmp` para evitar errores de permisos de escritura.

## Consecuencias
- **Positivas:** Alta seguridad (Principio de menor privilegio). Cumple con los estándares de seguridad de contenedores.
- **Negativas:** Requiere configuraciones personalizadas en las imágenes que por defecto asumen root (como Nginx).
