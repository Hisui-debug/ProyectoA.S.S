#!/bin/bash

function crear_red() {
    NOMBRE=$1
    BRIDGE=$2
    IP=$3

    cat > /tmp/$NOMBRE.xml <<EOF
<network>
  <name>$NOMBRE</name>
  <forward mode="nat"/>
  <bridge name="$BRIDGE"/>
  <ip address="$IP" netmask="255.255.255.0">
    <dhcp><range start="${IP%.*}.100" end="${IP%.*}.250"/></dhcp>
  </ip>
</network>
EOF

    virsh net-define /tmp/$NOMBRE.xml 2>/dev/null || true
    virsh net-start $NOMBRE 2>/dev/null || true
    virsh net-autostart $NOMBRE 2>/dev/null || true
    echo "Red $NOMBRE lista."
}

crear_red "hq-servidores" "virbr-hq" "10.10.1.1"
crear_red "ben-coa-servidores" "virbr-ben-coa" "10.10.17.1"
crear_red "ben-cor-servidores" "virbr-ben-cor" "10.10.49.1"
crear_red "nube-app" "virbr-nube" "10.20.1.1"
