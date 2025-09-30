#!/bin/bash
# Script simple de configuración para Bastion Host

set -e

# Actualizar sistema
apt-get update -y
apt-get upgrade -y

# Instalar herramientas básicas
apt-get install -y curl wget git htop tree vim net-tools tcpdump nmap telnet dnsutils jq unzip

# Instalar AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install
rm -rf awscliv2.zip aws/

# Configurar SSH
sed -i 's/#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
systemctl restart sshd

# Configurar firewall
ufw --force enable
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow out 22/tcp
ufw allow out 80/tcp
ufw allow out 443/tcp
ufw allow out 53/udp

# Crear usuario admin
useradd -m -s /bin/bash admin
usermod -aG sudo admin
mkdir -p /home/admin/.ssh
chmod 700 /home/admin/.ssh

# Crear script de monitoreo
cat > /usr/local/bin/network-monitor.sh << 'EOF'
#!/bin/bash
echo "=== Estado de la Red ==="
echo "Fecha: $(date)"
echo ""
echo "=== Interfaces de Red ==="
ip addr show
echo ""
echo "=== Tabla de Enrutamiento ==="
ip route show
echo ""
echo "=== Conexiones Activas ==="
ss -tuln
EOF

chmod +x /usr/local/bin/network-monitor.sh

# Crear script de conexión a servidor privado
cat > /usr/local/bin/connect-private.sh << 'EOF'
#!/bin/bash
if [ $# -eq 0 ]; then
    echo "Uso: connect-private.sh <ip_servidor_privado>"
    exit 1
fi
PRIVATE_IP=$1
echo "Conectando al servidor privado: $PRIVATE_IP"
ssh -o StrictHostKeyChecking=no ubuntu@$PRIVATE_IP
EOF

chmod +x /usr/local/bin/connect-private.sh

# Configurar motd
cat > /etc/motd << 'EOF'
===============================================
    BASTION HOST - Laboratorio de Red
===============================================
Servidor de acceso seguro para laboratorio de
administración de servidores en red.

Comandos útiles:
- network-monitor.sh    : Monitoreo de red
- connect-private.sh IP : Conectar a servidor privado
- htop                 : Monitor de procesos
- ss -tuln             : Conexiones de red
===============================================
EOF

echo "Configuración del Bastion Host completada"
