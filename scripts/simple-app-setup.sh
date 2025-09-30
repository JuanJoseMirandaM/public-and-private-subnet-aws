#!/bin/bash
# Script simple de configuración para App Server

set -e

# Actualizar sistema
apt-get update -y
apt-get upgrade -y

# Instalar herramientas básicas
apt-get install -y curl wget git htop tree vim net-tools tcpdump nmap telnet dnsutils jq unzip python3 python3-pip

# Instalar AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install
rm -rf awscliv2.zip aws/

# Instalar Flask
pip3 install flask requests

# Crear aplicación Flask
mkdir -p /opt/lab-app
cd /opt/lab-app

cat > app.py << 'EOF'
#!/usr/bin/env python3
from flask import Flask, jsonify
import datetime
import socket
import os

app = Flask(__name__)

@app.route('/')
def home():
    return jsonify({
        'message': 'Servidor de Aplicación Privado - Laboratorio de Red',
        'timestamp': datetime.datetime.now().isoformat(),
        'server_ip': socket.gethostbyname(socket.gethostname()),
        'environment': 'private_subnet',
        'status': 'active'
    })

@app.route('/api/status')
def status():
    return jsonify({
        'status': 'healthy',
        'timestamp': datetime.datetime.now().isoformat(),
        'server_info': {
            'hostname': socket.gethostname(),
            'ip': socket.gethostbyname(socket.gethostname())
        }
    })

@app.route('/api/test')
def test():
    return jsonify({
        'message': 'API funcionando correctamente',
        'timestamp': datetime.datetime.now().isoformat()
    })

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080, debug=True)
EOF

chmod +x app.py

# Crear servicio systemd
cat > /etc/systemd/system/lab-app.service << 'EOF'
[Unit]
Description=Laboratorio App Server
After=network.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/opt/lab-app
ExecStart=/usr/bin/python3 app.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# Habilitar y iniciar servicio
systemctl daemon-reload
systemctl enable lab-app
systemctl start lab-app

# Configurar firewall
ufw --force enable
ufw allow ssh
ufw allow 8080/tcp

echo "Configuración del App Server completada"
