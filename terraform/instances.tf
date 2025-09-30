# Instancias EC2 para la arquitectura de red

# Bastion Host - Servidor de acceso seguro
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name              = aws_key_pair.ssh_key.key_name
  vpc_security_group_ids = [aws_security_group.bastion.id]
  subnet_id             = aws_subnet.public.id
  iam_instance_profile  = aws_iam_instance_profile.ec2_instance_profile.name

  user_data = base64encode(templatefile("${path.module}/../scripts/simple-bastion-setup.sh", {
    project_name = var.project_name
  }))

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  tags = {
    Name        = "${var.project_name}-bastion"
    Type        = "Bastion"
    Environment = var.environment
  }
}

# Servidor Web Público
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name              = aws_key_pair.ssh_key.key_name
  vpc_security_group_ids = [aws_security_group.web_server.id]
  subnet_id             = aws_subnet.public.id
  iam_instance_profile  = aws_iam_instance_profile.ec2_instance_profile.name

  user_data = base64encode(templatefile("${path.module}/../scripts/simple-web-setup.sh", {
    project_name = var.project_name
    app_server_ip = aws_instance.app_server.private_ip
  }))

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  tags = {
    Name        = "${var.project_name}-web-server"
    Type        = "Web Server"
    Environment = var.environment
  }

  depends_on = [aws_instance.app_server]
}

# Servidor de Aplicación Privado
resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name              = aws_key_pair.ssh_key.key_name
  vpc_security_group_ids = [aws_security_group.app_server.id]
  subnet_id             = aws_subnet.private.id
  iam_instance_profile  = aws_iam_instance_profile.ec2_instance_profile.name

  user_data = base64encode(templatefile("${path.module}/../scripts/simple-app-setup.sh", {
    project_name = var.project_name
  }))

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  tags = {
    Name        = "${var.project_name}-app-server"
    Type        = "Application Server"
    Environment = var.environment
  }
}

# Elastic IP para Bastion Host (opcional, para IP fija)
resource "aws_eip" "bastion" {
  instance = aws_instance.bastion.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-bastion-eip"
  }
}

# Elastic IP para Web Server (opcional, para IP fija)
resource "aws_eip" "web_server" {
  instance = aws_instance.web_server.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-web-server-eip"
  }
}
