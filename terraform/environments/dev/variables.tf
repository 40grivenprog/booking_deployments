variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

# Shared Infrastructure (from shared/ outputs)
variable "vpc_id" {
  description = "VPC ID from shared infrastructure"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs from shared infrastructure"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "Public subnet IDs from shared infrastructure"
  type        = list(string)
}

variable "rds_address" {
  description = "RDS hostname from shared infrastructure"
  type        = string
}

variable "rds_port" {
  description = "RDS port from shared infrastructure"
  type        = number
  default     = 5432
}

variable "rds_security_group_id" {
  description = "RDS security group ID from shared infrastructure"
  type        = string
}

# Database Configuration
variable "db_name_dev" {
  description = "Dev database name (create manually on shared RDS: CREATE DATABASE booking_dev;)"
  type        = string
  default     = "booking_dev"
}

variable "db_username" {
  description = "Database username (same as shared RDS master username)"
  type        = string
  default     = "booking_admin"
}

variable "db_password" {
  description = "Database password (same as shared RDS master password)"
  type        = string
  sensitive   = true
}

# Network Configuration
variable "ecs_assign_public_ip" {
  description = "Assign public IP to ECS tasks (set true if no NAT Gateway in shared VPC)"
  type        = bool
  default     = true
}

# ECS Cluster Configuration
variable "enable_container_insights" {
  description = "Enable CloudWatch Container Insights"
  type        = bool
  default     = true
}

variable "use_fargate_spot" {
  description = "Use Fargate Spot for cost savings"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "enable_ecs_exec" {
  description = "Enable ECS Exec for debugging"
  type        = bool
  default     = false
}

# Booking API Configuration
variable "api_image_url" {
  description = "ECR URL for booking-api image (without tag)"
  type        = string
}

variable "api_image_tag" {
  description = "Tag for booking-api image"
  type        = string
  default     = "latest"
}

variable "api_container_port" {
  description = "Port exposed by booking-api container"
  type        = number
  default     = 8080
}

variable "api_cpu" {
  description = "Fargate CPU units for booking-api"
  type        = number
  default     = 256
}

variable "api_memory" {
  description = "Fargate memory in MB for booking-api"
  type        = number
  default     = 512
}

variable "api_desired_count" {
  description = "Desired number of booking-api tasks"
  type        = number
  default     = 1
}

# Booking Client Configuration
variable "client_image_url" {
  description = "ECR URL for booking-client image (without tag)"
  type        = string
}

variable "client_image_tag" {
  description = "Tag for booking-client image"
  type        = string
  default     = "latest"
}

variable "client_cpu" {
  description = "Fargate CPU units for booking-client"
  type        = number
  default     = 256
}

variable "client_memory" {
  description = "Fargate memory in MB for booking-client"
  type        = number
  default     = 512
}

variable "client_desired_count" {
  description = "Desired number of booking-client tasks"
  type        = number
  default     = 1
}

# ALB Configuration
variable "alb_certificate_arn" {
  description = "ARN of SSL certificate for HTTPS (optional)"
  type        = string
  default     = null
}

variable "enable_alb_deletion_protection" {
  description = "Enable deletion protection on ALB"
  type        = bool
  default     = false
}

# Secrets (sensitive values)
variable "jwt_secret" {
  description = "JWT signing secret"
  type        = string
  sensitive   = true
}

variable "telegram_bot_token" {
  description = "Telegram bot token"
  type        = string
  sensitive   = true
}

