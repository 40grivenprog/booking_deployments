variable "service_name" {
  description = "Name of the ECS service"
  type        = string
}

variable "cluster_id" {
  description = "ID of the ECS cluster"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for ECS tasks"
  type        = list(string)
}

variable "image_url" {
  description = "URL of the container image (without tag)"
  type        = string
}

variable "image_tag" {
  description = "Tag of the container image"
  type        = string
  default     = "latest"
}

variable "container_name" {
  description = "Name of the container"
  type        = string
}

variable "container_port" {
  description = "Port exposed by the container (null for services without ports like Telegram bot)"
  type        = number
  default     = null
}

variable "cpu" {
  description = "Fargate CPU units (256, 512, 1024, 2048, 4096)"
  type        = number
}

variable "memory" {
  description = "Fargate memory in MB"
  type        = number
}

variable "desired_count" {
  description = "Desired number of tasks"
  type        = number
  default     = 1
}

variable "environment_variables" {
  description = "Map of environment variables"
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "List of secrets from Secrets Manager"
  type = list(object({
    name       = string
    value_from = string
  }))
  default = []
}

variable "health_check" {
  description = "Container health check configuration"
  type = object({
    command     = list(string)
    interval    = number
    timeout     = number
    retries     = number
    start_period = number
  })
  default = null
}

variable "target_group_arn" {
  description = "ARN of the target group (if using ALB)"
  type        = string
  default     = null
}

variable "alb_security_group_id" {
  description = "Security group ID of the ALB (if using ALB)"
  type        = string
  default     = null
}


variable "assign_public_ip" {
  description = "Assign public IP to tasks (needed if using public subnets or no NAT)"
  type        = bool
  default     = false
}

variable "enable_execute_command" {
  description = "Enable ECS Exec for debugging"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

