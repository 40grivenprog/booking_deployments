output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = module.ecs_cluster.cluster_name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = module.ecs_cluster.cluster_arn
}

output "api_service_name" {
  description = "Name of the booking-api ECS service"
  value       = module.booking_api_service.service_name
}

output "client_service_name" {
  description = "Name of the booking-client ECS service"
  value       = module.booking_client_service.service_name
}

output "api_alb_dns_name" {
  description = "DNS name of the booking-api ALB"
  value       = module.booking_api_alb.alb_dns_name
}

output "api_url" {
  description = "URL to access booking-api (external via ALB)"
  value       = "http://${module.booking_api_alb.alb_dns_name}"
}

output "api_internal_dns" {
  description = "ALB DNS name for booking-api (used by booking-client)"
  value       = module.booking_api_alb.alb_dns_name
}

output "api_internal_url" {
  description = "ALB URL for booking-api (used by booking-client)"
  value       = "http://${module.booking_api_alb.alb_dns_name}"
}

output "api_task_definition_family" {
  description = "Task definition family for booking-api"
  value       = module.booking_api_service.task_definition_family
}

output "client_task_definition_family" {
  description = "Task definition family for booking-client"
  value       = module.booking_client_service.task_definition_family
}

output "api_log_group" {
  description = "CloudWatch log group for booking-api"
  value       = module.booking_api_service.log_group_name
}

output "client_log_group" {
  description = "CloudWatch log group for booking-client"
  value       = module.booking_client_service.log_group_name
}

output "database_connection_info" {
  description = "Database connection information"
  value = {
    host     = var.rds_address
    port     = var.rds_port
    database = var.db_name_dev
    username = var.db_username
  }
  sensitive = false
}

output "db_migration_task_definition" {
  description = "Database migration task definition"
  value = {
    arn      = module.db_migration.task_definition_arn
    family   = module.db_migration.task_definition_family
    revision = module.db_migration.task_definition_revision
  }
}

output "network_info" {
  description = "Network information for ECS tasks"
  value = {
    subnet_ids        = var.public_subnet_ids
    security_group_id = module.booking_api_service.security_group_id
  }
}

