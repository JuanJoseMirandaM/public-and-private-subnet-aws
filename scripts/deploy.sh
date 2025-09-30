#!/bin/bash
# Script de despliegue para la arquitectura de red AWS
# Laboratorio de Administración de Servidores en Red

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para logging con colores
log() {
    echo -e "${BLUE}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar prerrequisitos
check_prerequisites() {
    log "Verificando prerrequisitos..."
    
    # Verificar AWS CLI
    if ! command -v aws &> /dev/null; then
        error "AWS CLI no está instalado. Por favor instálalo primero."
        exit 1
    fi
    
    # Verificar Terraform
    if ! command -v terraform &> /dev/null; then
        error "Terraform no está instalado. Por favor instálalo primero."
        exit 1
    fi
    
    # Verificar configuración de AWS
    if ! aws sts get-caller-identity &> /dev/null; then
        error "AWS CLI no está configurado. Ejecuta 'aws configure' primero."
        exit 1
    fi
    
    success "Prerrequisitos verificados correctamente"
}

# Función para mostrar ayuda
show_help() {
    echo "Script de despliegue para arquitectura de red AWS"
    echo ""
    echo "Uso: $0 [OPCIÓN]"
    echo ""
    echo "Opciones:"
    echo "  deploy      Desplegar la infraestructura completa"
    echo "  destroy     Destruir la infraestructura"
    echo "  plan        Mostrar plan de Terraform sin aplicar"
    echo "  status      Mostrar estado de la infraestructura"
    echo "  connect     Mostrar comandos de conexión"
    echo "  help        Mostrar esta ayuda"
    echo ""
    echo "Ejemplos:"
    echo "  $0 deploy    # Desplegar todo"
    echo "  $0 plan      # Ver qué se va a crear"
    echo "  $0 destroy   # Eliminar todo"
}

# Función para desplegar
deploy() {
    log "Iniciando despliegue de la arquitectura de red AWS..."
    
    cd terraform
    
    # Inicializar Terraform
    log "Inicializando Terraform..."
    terraform init
    
    # Validar configuración
    log "Validando configuración de Terraform..."
    terraform validate
    
    # Mostrar plan
    log "Mostrando plan de despliegue..."
    terraform plan -out=tfplan
    
    # Confirmar despliegue
    echo ""
    warning "¿Deseas continuar con el despliegue? (y/N)"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        log "Aplicando configuración de Terraform..."
        terraform apply tfplan
        
        if [ $? -eq 0 ]; then
            success "Despliegue completado exitosamente!"
            show_connection_info
        else
            error "Error durante el despliegue"
            exit 1
        fi
    else
        warning "Despliegue cancelado por el usuario"
        exit 0
    fi
}

# Función para destruir
destroy() {
    log "Iniciando destrucción de la infraestructura..."
    
    cd terraform
    
    # Mostrar recursos que se van a destruir
    log "Mostrando recursos que se van a destruir..."
    terraform plan -destroy
    
    # Confirmar destrucción
    echo ""
    warning "¿Estás seguro de que deseas destruir toda la infraestructura? (y/N)"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        log "Destruyendo infraestructura..."
        terraform destroy -auto-approve
        
        if [ $? -eq 0 ]; then
            success "Infraestructura destruida exitosamente!"
        else
            error "Error durante la destrucción"
            exit 1
        fi
    else
        warning "Destrucción cancelada por el usuario"
        exit 0
    fi
}

# Función para mostrar plan
plan() {
    log "Mostrando plan de Terraform..."
    
    cd terraform
    terraform init
    terraform plan
}

# Función para mostrar estado
status() {
    log "Mostrando estado de la infraestructura..."
    
    cd terraform
    terraform init
    terraform show
}

# Función para mostrar información de conexión
show_connection_info() {
    log "Obteniendo información de conexión..."
    
    cd terraform
    
    # Obtener outputs
    BASTION_IP=$(terraform output -raw bastion_public_ip 2>/dev/null || echo "No disponible")
    WEB_SERVER_IP=$(terraform output -raw web_server_public_ip 2>/dev/null || echo "No disponible")
    APP_SERVER_IP=$(terraform output -raw app_server_private_ip 2>/dev/null || echo "No disponible")
    SSH_KEY_PATH=$(terraform output -raw ssh_key_path 2>/dev/null || echo "No disponible")
    
    echo ""
    echo "==============================================="
    echo "    INFORMACIÓN DE CONEXIÓN"
    echo "==============================================="
    echo ""
    echo "🔑 Clave SSH: $SSH_KEY_PATH"
    echo ""
    echo "🖥️  Bastion Host (Acceso a servidor privado):"
    echo "   IP: $BASTION_IP"
    echo "   SSH: ssh -i $SSH_KEY_PATH ubuntu@$BASTION_IP"
    echo ""
    echo "🌐 Web Server (Acceso directo):"
    echo "   IP: $WEB_SERVER_IP"
    echo "   URL: http://$WEB_SERVER_IP/"
    echo "   API: http://$WEB_SERVER_IP/api/"
    echo "   SSH: ssh -i $SSH_KEY_PATH ubuntu@$WEB_SERVER_IP"
    echo ""
    echo "🔒 App Server (Vía Bastion):"
    echo "   IP Privada: $APP_SERVER_IP"
    echo "   SSH: ssh -i $SSH_KEY_PATH -J ubuntu@$BASTION_IP ubuntu@$APP_SERVER_IP"
    echo "   API Local: http://$APP_SERVER_IP:8080/"
    echo ""
    echo "==============================================="
    echo ""
    echo "📋 Comandos útiles:"
    echo "   Ver estado: $0 status"
    echo "   Conectar: $0 connect"
    echo "   Destruir: $0 destroy"
    echo ""
}

# Función para mostrar comandos de conexión
connect() {
    show_connection_info
}

# Función principal
main() {
    case "${1:-help}" in
        deploy)
            check_prerequisites
            deploy
            ;;
        destroy)
            check_prerequisites
            destroy
            ;;
        plan)
            check_prerequisites
            plan
            ;;
        status)
            check_prerequisites
            status
            ;;
        connect)
            connect
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            error "Opción no válida: $1"
            show_help
            exit 1
            ;;
    esac
}

# Ejecutar función principal
main "$@"
