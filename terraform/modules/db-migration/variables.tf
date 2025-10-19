variable "task_name" {
  description = "Name of the ECS task definition"
  type        = string
}

variable "container_name" {
  description = "Name of the container"
  type        = string
  default     = "db-migration"
}

variable "image_url" {
  description = "URL of the Docker image"
  type        = string
}

variable "image_tag" {
  description = "Tag of the Docker image"
  type        = string
  
}

variable "cpu" {
  description = "CPU units for the task"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Memory for the task"
  type        = number
  default     = 512
}

variable "environment_variables" {
  description = "Environment variables for the container"
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Secrets from AWS Secrets Manager"
  type = list(object({
    name       = string
    value_from = string
  }))
  default = []
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-central-1"
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
