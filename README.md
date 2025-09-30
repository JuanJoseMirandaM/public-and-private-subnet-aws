# Arquitectura de Red AWS con IAM y EC2

## Descripción General

Este proyecto implementa una arquitectura de red segura en AWS que incluye subredes públicas y privadas, con dos escenarios de acceso diferentes utilizando IAM para gestión de permisos y EC2 para los servidores.

## Arquitectura

### Componentes Principales

1. **VPC (Virtual Private Cloud)**
   - Red virtual aislada en AWS
   - Rango de IP: 10.0.0.0/16

2. **Subredes**
   - **Subred Pública**: 10.0.1.0/24 (AZ-a)
   - **Subred Privada**: 10.0.2.0/24 (AZ-b)

3. **Internet Gateway**
   - Permite comunicación bidireccional con Internet

4. **NAT Gateway**
   - Permite a instancias en subred privada acceder a Internet
   - Ubicado en subred pública

5. **Route Tables**
   - Tabla de rutas pública: dirige tráfico a Internet Gateway
   - Tabla de rutas privada: dirige tráfico a NAT Gateway

6. **Instancias EC2**
   - **Bastion Host**: En subred pública (10.0.1.10)
   - **Servidor Web Público**: En subred pública (10.0.1.20)
   - **Servidor Aplicación Privado**: En subred privada (10.0.2.10)

## Escenarios de Acceso

### Escenario 1: Acceso Directo a Servidor Público
- **Objetivo**: Usuario se conecta directamente al servidor en subred pública
- **Flujo**: Internet → Internet Gateway → Servidor Web Público
- **Puerto**: 80 (HTTP) y 443 (HTTPS)
- **Seguridad**: Grupo de seguridad permite tráfico HTTP/HTTPS desde Internet

### Escenario 2: Acceso a Servidor Privado vía Bastion Host
- **Objetivo**: Usuario accede al servidor en subred privada usando bastion host
- **Flujo**: Internet → Internet Gateway → Bastion Host → Servidor Aplicación Privado
- **Puerto**: 22 (SSH) para bastion, luego SSH interno al servidor privado
- **Seguridad**: 
  - Bastion: SSH desde Internet (puerto 22)
  - Servidor Privado: SSH solo desde bastion (puerto 22)

## Configuración de Seguridad

### Grupos de Seguridad

#### 1. Bastion Host Security Group
```yaml
Inbound Rules:
  - SSH (22): 0.0.0.0/0 (desde Internet)
Outbound Rules:
  - SSH (22): 10.0.2.0/24 (hacia subred privada)
  - HTTP (80): 0.0.0.0/0 (para actualizaciones)
  - HTTPS (443): 0.0.0.0/0 (para actualizaciones)
```

#### 2. Servidor Web Público Security Group
```yaml
Inbound Rules:
  - HTTP (80): 0.0.0.0/0 (desde Internet)
  - HTTPS (443): 0.0.0.0/0 (desde Internet)
  - SSH (22): 10.0.1.0/24 (desde subred pública)
Outbound Rules:
  - HTTP (80): 0.0.0.0/0 (hacia Internet)
  - HTTPS (443): 0.0.0.0/0 (hacia Internet)
```

#### 3. Servidor Aplicación Privado Security Group
```yaml
Inbound Rules:
  - SSH (22): 10.0.1.0/24 (solo desde bastion)
  - HTTP (80): 10.0.1.0/24 (desde subred pública)
  - Custom TCP (8080): 10.0.1.0/24 (aplicación)
Outbound Rules:
  - HTTP (80): 0.0.0.0/0 (hacia Internet vía NAT)
  - HTTPS (443): 0.0.0.0/0 (hacia Internet vía NAT)
```

### Políticas IAM

#### 1. EC2 Instance Role
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeInstances",
        "ec2:DescribeSecurityGroups",
        "ssm:GetParameter",
        "ssm:GetParameters"
      ],
      "Resource": "*"
    }
  ]
}
```

#### 2. Terraform Execution Role
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ec2:*",
        "iam:*",
        "vpc:*",
        "route53:*"
      ],
      "Resource": "*"
    }
  ]
}
```

## Justificación de Diseño

### 1. Separación de Subredes
- **Subred Pública**: Para recursos que requieren acceso directo desde Internet
- **Subred Privada**: Para recursos sensibles que requieren acceso controlado

### 2. Bastion Host
- **Propósito**: Punto de entrada seguro para acceder a recursos privados
- **Beneficios**: 
  - Reduce superficie de ataque
  - Centraliza acceso SSH
  - Facilita auditoría de accesos

### 3. NAT Gateway
- **Propósito**: Permite a instancias privadas acceder a Internet sin exposición directa
- **Beneficios**:
  - Actualizaciones de seguridad
  - Descarga de paquetes
  - Mantiene privacidad de IPs internas

### 4. Grupos de Seguridad
- **Principio de Menor Privilegio**: Solo puertos necesarios están abiertos
- **Segmentación**: Diferentes reglas para diferentes tipos de servidores
- **Defensa en Profundidad**: Múltiples capas de seguridad

## Mejores Prácticas Implementadas

### 1. Seguridad de Red
- Uso de subredes privadas para recursos sensibles
- Bastion host para acceso controlado
- Grupos de seguridad restrictivos
- NAT Gateway para salida controlada a Internet

### 2. Gestión de Acceso (IAM)
- Roles específicos para cada tipo de instancia
- Políticas con permisos mínimos necesarios
- Separación de responsabilidades

### 3. Monitoreo y Auditoría
- CloudTrail para auditoría de API calls
- VPC Flow Logs para monitoreo de tráfico
- CloudWatch para métricas de instancias

### 4. Alta Disponibilidad
- Múltiples Availability Zones
- Load Balancer para distribución de carga
- Auto Scaling Groups para escalabilidad

## Estructura del Proyecto

```
tarea 1/
├── README.md                 # Este archivo
├── diagrams/
│   └── aws-architecture.md  # Diagrama de arquitectura
├── terraform/
│   ├── main.tf             # Configuración principal
│   ├── variables.tf        # Variables de entrada
│   ├── outputs.tf          # Valores de salida
│   ├── security-groups.tf  # Grupos de seguridad
│   ├── iam.tf             # Roles y políticas IAM
│   └── instances.tf       # Instancias EC2
└── scripts/
    ├── deploy.sh          # Script de despliegue
    ├── configure-bastion.sh # Configuración bastion
    └── configure-servers.sh # Configuración servidores
```

## Instrucciones de Despliegue

### Prerrequisitos
1. AWS CLI configurado
2. Terraform instalado (v1.0+)
3. Clave SSH para acceso a instancias

### Pasos de Despliegue
1. Clonar el repositorio
2. Configurar variables en `terraform/variables.tf`
3. Ejecutar `terraform init`
4. Ejecutar `terraform plan`
5. Ejecutar `terraform apply`

### Verificación
1. Verificar conectividad al servidor público
2. Verificar acceso SSH al bastion host
3. Verificar acceso al servidor privado vía bastion

## Costos Estimados (Región us-east-1)

- **EC2 Instances** (3x t2.micro): ~$15/mes
- **NAT Gateway**: ~$45/mes
- **Data Transfer**: Variable según uso
- **Total estimado**: ~$60-80/mes

## Consideraciones de Seguridad

1. **Rotación de Claves**: Implementar rotación automática de claves SSH
2. **Monitoreo**: Configurar alertas de CloudWatch
3. **Backup**: Implementar snapshots automáticos de EBS
4. **Parches**: Mantener instancias actualizadas
5. **WAF**: Considerar Web Application Firewall para tráfico web

## Troubleshooting

### Problemas Comunes
1. **No se puede conectar al bastion**: Verificar grupo de seguridad
2. **No se puede acceder al servidor privado**: Verificar routing table
3. **Instancias no pueden acceder a Internet**: Verificar NAT Gateway

### Comandos Útiles
```bash
# Verificar conectividad
ssh -i key.pem ec2-user@bastion-ip

# Desde bastion, acceder a servidor privado
ssh ec2-user@private-server-ip

# Verificar grupos de seguridad
aws ec2 describe-security-groups --group-ids sg-xxxxx
```

## Contacto

Para preguntas o soporte, contactar al equipo de desarrollo.
