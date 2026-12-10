#!/bin/bash
echo "=== Probando servicios (Puertos) ==="

# Zabbix Server (puerto 10051)
if nc -zv 10.10.1.20 10051 > /dev/null 2>&1; then echo "✅ Zabbix Server activo"; else echo "❌ Zabbix Server caído"; fi

# Zabbix Agentes (puerto 10050)
if nc -zv 10.10.17.10 10050 > /dev/null 2>&1; then echo "✅ Agente Correo activo"; else echo "❌ Agente Correo caído"; fi
if nc -zv 10.20.1.10 10050 > /dev/null 2>&1; then echo "✅ Agente Tienda activo"; else echo "❌ Agente Tienda caído"; fi
if nc -zv 10.10.49.10 10050 > /dev/null 2>&1; then echo "✅ Agente Windows activo"; else echo "❌ Agente Windows caído"; fi

# Correo (SMTP puerto 25)
if nc -zv 10.10.17.10 25 > /dev/null 2>&1; then echo "✅ Postfix activo"; else echo "❌ Postfix caído"; fi

# Tienda (HTTP puerto 80)
if curl -s -o /dev/null -w "%{http_code}" http://10.20.1.10 | grep -q "200"; then echo "✅ Tienda Web activa"; else echo "❌ Tienda Web caída"; fi
