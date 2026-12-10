.PHONY: deploy destroy routing red vms test

deploy: red routing vms
@echo "✅ Despliegue de la plataforma completado."

red:
@echo "Creando redes libvirt..."
bash aprovisionamiento/crear-redes.sh

routing:
@echo "Configurando ruteo nftables..."
sudo install -m 755 aprovisionamiento/routing/libvirt-routing.sh /usr/local/sbin/
sudo install -m 644 aprovisionamiento/routing/libvirt-routing.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now libvirt-routing.service

vms:
@echo "Creando VMs Debian..."
bash aprovisionamiento/crear-vms.sh

destroy:
@echo "Destruyendo VMs y redes..."
-virsh destroy hq-xal-mon01 || true
-virsh undefine hq-xal-mon01 || true
-virsh destroy ben-coa-mail01 || true
-virsh undefine ben-coa-mail01 || true
-virsh destroy nube-app01 || true
-virsh undefine nube-app01 || true
-virsh destroy ben-cor-dc01 || true
-virsh undefine ben-cor-dc01 || true
-virsh net-destroy hq-servidores || true
-virsh net-destroy ben-coa-servidores || true
-virsh net-destroy ben-cor-servidores || true
-virsh net-destroy nube-app || true
@echo " Destrucción completada."

test:
@echo "Probando conectividad..."
ping -c 1 10.10.1.20
ping -c 1 10.10.17.10
ping -c 1 10.20.1.10
ping -c 1 10.10.49.10
