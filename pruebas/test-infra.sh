#!/bin/bash
echo "=== Probando conectividad de red (Ping) ==="
for ip in 10.10.1.20 10.10.17.10 10.20.1.10 10.10.49.10; do
    if ping -c 1 -W 2 $ip > /dev/null 2>&1; then
        echo "✅ $ip responde"
    else
        echo "❌ $ip NO responde"
    fi
done
