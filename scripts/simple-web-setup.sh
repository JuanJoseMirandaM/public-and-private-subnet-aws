#!/bin/bash
# Script simple de configuración para Web Server

set -e

# Variables
APP_SERVER_IP="${app_server_ip}"

# Actualizar sistema
apt-get update -y
apt-get upgrade -y

# Instalar herramientas básicas
apt-get install -y curl wget git htop tree vim net-tools tcpdump nmap telnet dnsutils jq unzip nginx

# Instalar AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install
rm -rf awscliv2.zip aws/

# Configurar Nginx
systemctl enable nginx
systemctl start nginx

# Crear configuración de Nginx
cat > /etc/nginx/sites-available/lab-proxy << EOF
server {
    listen 80;
    server_name _;
    
    location / {
        root /var/www/html;
        index index.html index.htm;
        try_files \$$uri \$$uri/ =404;
    }
    
    location /api/ {
        proxy_pass http://$APP_SERVER_IP:8080/;
        proxy_set_header Host \$$host;
        proxy_set_header X-Real-IP \$$remote_addr;
        proxy_set_header X-Forwarded-For \$$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$$scheme;
    }
}
EOF

# Habilitar sitio
ln -sf /etc/nginx/sites-available/lab-proxy /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# Crear página web
mkdir -p /var/www/html
cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Laboratorio de Red - Web Server</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background-color: #f4f4f4; }
        .container { max-width: 800px; margin: 0 auto; background: white; padding: 30px; border-radius: 10px; }
        h1 { color: #333; text-align: center; }
        .info { background: #e7f3ff; padding: 15px; border-radius: 5px; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🌐 Laboratorio de Administración de Red</h1>
        <h2>Web Server</h2>
        
        <div class="info">
            <h3>📊 Estado del Servidor</h3>
            <p>✅ Servidor Web Activo</p>
            <p>IP Pública: <span id="public-ip">Cargando...</span></p>
            <p>IP Privada: <span id="private-ip">Cargando...</span></p>
        </div>
        
        <div class="info">
            <h3>🔗 Endpoints Disponibles</h3>
            <p>GET / - Página principal (este sitio)</p>
            <p>GET /api/ - API del servidor de aplicación</p>
        </div>
    </div>
    
    <script>
        fetch('http://169.254.169.254/latest/meta-data/public-ipv4')
            .then(response => response.text())
            .then(data => document.getElementById('public-ip').textContent = data)
            .catch(() => document.getElementById('public-ip').textContent = 'No disponible');
        
        fetch('http://169.254.169.254/latest/meta-data/local-ipv4')
            .then(response => response.text())
            .then(data => document.getElementById('private-ip').textContent = data)
            .catch(() => document.getElementById('private-ip').textContent = 'No disponible');
    </script>
</body>
</html>
EOF

# Configurar Nginx
systemctl reload nginx

# Configurar firewall
ufw --force enable
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp

echo "Configuración del Web Server completada"
