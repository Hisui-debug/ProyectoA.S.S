#!/bin/bash

BASE_IMG="/var/lib/libvirt/images/debian-13-base.qcow2"
PUB_KEY=$(cat $HOME/.ssh/id_ed25519.pub)

function crear_vm() {
    NOMBRE=$1
    IP=$2
    GATEWAY=$3
    RED=$4

    echo "Creando $NOMBRE..."
    sudo qemu-img create -f qcow2 -b $BASE_IMG -F qcow2 /var/lib/libvirt/images/$NOMBRE.qcow2 40G

    sudo virt-customize -a /var/lib/libvirt/images/$NOMBRE.qcow2 \
      --run-command "useradd -m -s /bin/bash debian" \
      --run-command "echo 'debian:Litoral2026' | chpasswd" \
      --run-command "usermod -aG sudo debian" \
      --run-command "echo 'debian ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/debian" \
      --run-command "chmod 440 /etc/sudoers.d/debian" \
      --ssh-inject debian:string:"$PUB_KEY" \
      --install openssh-server \
      --run-command "ssh-keygen -A" \
      --run-command "systemctl enable ssh" \
      --run-command "sed -i 's/GRUB_TERMINAL_OUTPUT=\"gfxterm serial\"/GRUB_TERMINAL_OUTPUT=\"console serial\"/' /etc/default/grub && update-grub" \
      --run-command "printf '[Match]\nName=en*\n\n[Network]\nAddress=$IP/24\nGateway=$GATEWAY\nDNS=$GATEWAY\n' > /etc/systemd/network/10-static.network" \
      --run-command "systemctl enable systemd-networkd systemd-resolved" \
      --run-command "systemctl disable cloud-init cloud-init-local cloud-config cloud-final 2>/dev/null || true"

    sudo virt-install \
      --name $NOMBRE \
      --memory 4096 \
      --vcpus 2 \
      --disk path=/var/lib/libvirt/images/$NOMBRE.qcow2,format=qcow2 \
      --os-variant debian13 \
      --network network=$RED \
      --import \
      --noautoconsole \
      --graphics none \
      --console pty,target_type=serial
}

crear_vm "hq-xal-mon01" "10.10.1.20" "10.10.1.1" "hq-servidores"
crear_vm "ben-coa-mail01" "10.10.17.10" "10.10.17.1" "ben-coa-servidores"
crear_vm "nube-app01" "10.20.1.10" "10.20.1.1" "nube-app"
