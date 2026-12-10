# Configuración de Servicios

Los siguientes servicios fueron configurados de forma manual debido a la naturaleza del laboratorio. Aquí se documentan los pasos ejecutados:

1. **Zabbix Server (`hq-xal-mon01`)**: Se instaló Zabbix 7.0 LTS, MariaDB, y se importó el esquema SQL. Se habilitó el frontend web en Apache.
2. **Correo (`ben-coa-mail01`)**: Se configuró Postfix (SMTP), Dovecot (IMAP) con Maildir, y OpenDKIM con selector `raiz2026`. Se probó el envío con los usuarios `rsolis` e `imendoza`.
3. **Windows Server 2025 (`ben-cor-dc01`)**: Instalación manual de la ISO, configuración de IP estática 10.10.49.10, promoción a Controlador de Dominio de un nuevo bosque `ad.litoralcafe.mx` con NetBIOS `LITORAL`.
