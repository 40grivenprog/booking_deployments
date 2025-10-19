# VPC Outputs
output "vpc_id" {
  description = "ID of the shared VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

# ECR Outputs
output "ecr_repository_urls" {
  description = "Map of ECR repository URLs"
  value       = module.ecr.repository_urls
}

output "ecr_registry_id" {
  description = "ECR registry ID"
  value       = module.ecr.registry_id
}

output "docker_login_command" {
  description = "Command to login to ECR"
  value       = "aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${module.ecr.registry_id}.dkr.ecr.${var.aws_region}.amazonaws.com"
}

# RDS Outputs
output "rds_endpoint" {
  description = "RDS connection endpoint"
  value       = module.rds.db_instance_endpoint
}

output "rds_address" {
  description = "RDS hostname"
  value       = module.rds.db_instance_address
}

output "rds_port" {
  description = "RDS port"
  value       = module.rds.db_instance_port
}

output "rds_security_group_id" {
  description = "RDS security group ID"
  value       = module.rds.db_security_group_id
}

output "rds_master_username" {
  description = "RDS master username"
  value       = module.rds.db_instance_username
  sensitive   = true
}

# Connection strings for dev and prod databases
output "dev_database_connection" {
  description = "Connection string for dev database (create booking_dev manually)"
  value       = "postgresql://${module.rds.db_instance_username}:YOUR_PASSWORD@${module.rds.db_instance_address}:${module.rds.db_instance_port}/booking_dev"
  sensitive   = true
}

output "prod_database_connection" {
  description = "Connection string for prod database (create booking_prod manually)"
  value       = "postgresql://${module.rds.db_instance_username}:YOUR_PASSWORD@${module.rds.db_instance_address}:${module.rds.db_instance_port}/booking_prod"
  sensitive   = true
}

# Instructions
output "post_apply_instructions" {
  description = "Instructions after applying shared infrastructure"
  sensitive   = true
  value = <<-EOT
  
  ========================================
  Shared Infrastructure Created!
  ========================================
  
  Next steps:
  
  1. Create dev and prod databases on RDS:
     
     psql -h ${module.rds.db_instance_address} -U ${module.rds.db_instance_username} -d postgres
     
     Then run:
     CREATE DATABASE booking_dev;
     CREATE DATABASE booking_prod;
     
  2. Note the ECR repository URLs:
     ${join("\n     ", [for name, url in module.ecr.repository_urls : "${name}: ${url}"])}
  
  3. Use these values in dev and prod terraform.tfvars:
     vpc_id             = "${module.vpc.vpc_id}"
     private_subnet_ids = ${jsonencode(module.vpc.private_subnet_ids)}
     public_subnet_ids  = ${jsonencode(module.vpc.public_subnet_ids)}
     rds_address        = "${module.rds.db_instance_address}"
     rds_port           = ${module.rds.db_instance_port}
     
  ========================================
  
  EOT
}
