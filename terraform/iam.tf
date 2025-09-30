# Configuración de IAM para la arquitectura de red

# IAM Role para instancias EC2
resource "aws_iam_role" "ec2_instance_role" {
  name = "${var.project_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-ec2-role"
  }
}

# IAM Policy para instancias EC2
resource "aws_iam_policy" "ec2_instance_policy" {
  name        = "${var.project_name}-ec2-policy"
  description = "Política para instancias EC2 del laboratorio"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSubnets",
          "ec2:DescribeVpcs",
          "ec2:DescribeRouteTables",
          "ec2:DescribeNetworkInterfaces",
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath",
          "ssm:DescribeParameters",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-ec2-policy"
  }
}

# Attach policy al role
resource "aws_iam_role_policy_attachment" "ec2_instance_policy_attachment" {
  role       = aws_iam_role.ec2_instance_role.name
  policy_arn = aws_iam_policy.ec2_instance_policy.arn
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2_instance_role.name

  tags = {
    Name = "${var.project_name}-ec2-profile"
  }
}

# IAM Role para Terraform (para uso en laboratorio)
resource "aws_iam_role" "terraform_role" {
  name = "${var.project_name}-terraform-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-terraform-role"
  }
}

# Data source para obtener el account ID actual
data "aws_caller_identity" "current" {}

# IAM Policy para Terraform
resource "aws_iam_policy" "terraform_policy" {
  name        = "${var.project_name}-terraform-policy"
  description = "Política para ejecutar Terraform en el laboratorio"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:*",
          "iam:*",
          "vpc:*",
          "route53:*",
          "s3:*",
          "logs:*",
          "cloudwatch:*",
          "ssm:*"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-terraform-policy"
  }
}

# Attach policy al role de Terraform
resource "aws_iam_role_policy_attachment" "terraform_policy_attachment" {
  role       = aws_iam_role.terraform_role.name
  policy_arn = aws_iam_policy.terraform_policy.arn
}

# IAM User para laboratorio (opcional)
resource "aws_iam_user" "lab_user" {
  name = "${var.project_name}-lab-user"
  path = "/"

  tags = {
    Name = "${var.project_name}-lab-user"
  }
}

# IAM Access Key para el usuario de laboratorio
resource "aws_iam_access_key" "lab_user_key" {
  user = aws_iam_user.lab_user.name
}

# Attach policy al usuario de laboratorio
resource "aws_iam_user_policy_attachment" "lab_user_policy_attachment" {
  user       = aws_iam_user.lab_user.name
  policy_arn = aws_iam_policy.terraform_policy.arn
}

# IAM Group para usuarios del laboratorio
resource "aws_iam_group" "lab_group" {
  name = "${var.project_name}-lab-group"
  path = "/"
}

# Attach policy al grupo
resource "aws_iam_group_policy_attachment" "lab_group_policy_attachment" {
  group      = aws_iam_group.lab_group.name
  policy_arn = aws_iam_policy.terraform_policy.arn
}

# Agregar usuario al grupo
resource "aws_iam_user_group_membership" "lab_user_group" {
  user   = aws_iam_user.lab_user.name
  groups = [aws_iam_group.lab_group.name]
}
