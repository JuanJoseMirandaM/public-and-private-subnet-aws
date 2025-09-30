# Outputs de Terraform para la arquitectura de red

# Información de la VPC
output "vpc_id" {
  description = "ID de la VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block de la VPC"
  value       = aws_vpc.main.cidr_block
}

# Información de las subredes
output "public_subnet_id" {
  description = "ID de la subred pública"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "ID de la subred privada"
  value       = aws_subnet.private.id
}

# Información de las instancias
output "bastion_instance_id" {
  description = "ID de la instancia Bastion"
  value       = aws_instance.bastion.id
}

output "bastion_public_ip" {
  description = "IP pública del Bastion Host"
  value       = aws_eip.bastion.public_ip
}

output "bastion_private_ip" {
  description = "IP privada del Bastion Host"
  value       = aws_instance.bastion.private_ip
}

output "web_server_instance_id" {
  description = "ID de la instancia Web Server"
  value       = aws_instance.web_server.id
}

output "web_server_public_ip" {
  description = "IP pública del Web Server"
  value       = aws_eip.web_server.public_ip
}

output "web_server_private_ip" {
  description = "IP privada del Web Server"
  value       = aws_instance.web_server.private_ip
}

output "app_server_instance_id" {
  description = "ID de la instancia App Server"
  value       = aws_instance.app_server.id
}

output "app_server_private_ip" {
  description = "IP privada del App Server"
  value       = aws_instance.app_server.private_ip
}

# Información de seguridad
output "bastion_security_group_id" {
  description = "ID del Security Group del Bastion"
  value       = aws_security_group.bastion.id
}

output "web_server_security_group_id" {
  description = "ID del Security Group del Web Server"
  value       = aws_security_group.web_server.id
}

output "app_server_security_group_id" {
  description = "ID del Security Group del App Server"
  value       = aws_security_group.app_server.id
}

# Información de IAM
output "ec2_instance_profile_arn" {
  description = "ARN del Instance Profile de EC2"
  value       = aws_iam_instance_profile.ec2_instance_profile.arn
}

output "lab_user_access_key_id" {
  description = "Access Key ID del usuario de laboratorio"
  value       = aws_iam_access_key.lab_user_key.id
  sensitive   = true
}

output "lab_user_secret_access_key" {
  description = "Secret Access Key del usuario de laboratorio"
  value       = aws_iam_access_key.lab_user_key.secret
  sensitive   = true
}

# Información de conectividad
output "ssh_connection_bastion" {
  description = "Comando SSH para conectar al Bastion Host"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_eip.bastion.public_ip}"
}

output "ssh_connection_web_server" {
  description = "Comando SSH para conectar al Web Server"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_eip.web_server.public_ip}"
}

output "ssh_connection_app_server_via_bastion" {
  description = "Comando SSH para conectar al App Server vía Bastion"
  value       = "ssh -i ${var.key_name}.pem -J ubuntu@${aws_eip.bastion.public_ip} ubuntu@${aws_instance.app_server.private_ip}"
}

# URLs de acceso
output "web_server_url" {
  description = "URL del Web Server"
  value       = "http://${aws_eip.web_server.public_ip}"
}

output "app_server_api_url" {
  description = "URL de la API del App Server (vía Web Server)"
  value       = "http://${aws_eip.web_server.public_ip}:8080"
}

# Información de la clave SSH
output "ssh_key_path" {
  description = "Ruta del archivo de clave SSH privada"
  value       = "${path.module}/../scripts/${var.key_name}.pem"
}

# Resumen de la arquitectura
output "architecture_summary" {
  description = "Resumen de la arquitectura desplegada"
  value = {
    vpc_id                = aws_vpc.main.id
    public_subnet_cidr    = var.public_subnet_cidr
    private_subnet_cidr   = var.private_subnet_cidr
    bastion_public_ip     = aws_eip.bastion.public_ip
    web_server_public_ip  = aws_eip.web_server.public_ip
    app_server_private_ip = aws_instance.app_server.private_ip
    region                = var.aws_region
  }
}
