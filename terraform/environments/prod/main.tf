# Production environment uses shared VPC and RDS
# Creates only ECS services with production-grade configuration

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # Configure this before running terraform init
    # bucket         = "your-terraform-state-bucket"
    # key            = "booking-app/prod/terraform.tfstate"
    # region         = "eu-central-1"
    # encrypt        = true
    # dynamodb_table = "terraform-state-lock"
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# Data sources for shared infrastructure (created in shared/)
data "aws_vpc" "shared" {
  id = var.vpc_id
}

data "aws_security_group" "rds" {
  id = var.rds_security_group_id
}

module "ecs_cluster" {
  source = "../../modules/ecs-cluster"

  cluster_name              = "${var.project_name}-${var.environment}"
  enable_container_insights = var.enable_container_insights
  use_fargate_spot         = var.use_fargate_spot
  log_retention_days       = var.log_retention_days

  tags = {
    Component = "ECS"
  }
}


# Application Load Balancer for booking-api (BEFORE secrets!)
module "booking_api_alb" {
  source = "../../modules/alb"

  name       = "${var.project_name}-api-${var.environment}"
  vpc_id     = var.vpc_id
  subnet_ids = var.public_subnet_ids
  internal   = false

  target_port = var.api_container_port

  health_check = {
    path                = "/health"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

  certificate_arn            = var.alb_certificate_arn
  enable_deletion_protection = var.enable_alb_deletion_protection

  tags = {
    Component = "ALB"
    Service   = "booking-api"
  }
}

# Secrets Manager for booking-api
module "booking_api_secrets" {
  source = "../../modules/secrets"

  name_prefix = "${var.environment}/booking-api"

  secrets = {
    db-password = {
      value       = var.db_password
      description = "PostgreSQL password"
    }
    jwt-secret = {
      value       = var.jwt_secret
      description = "JWT signing secret"
    }
  }

  tags = {
    Component = "Secrets"
    Service   = "booking-api"
  }
}

# Secrets Manager for booking-client (uses ALB DNS automatically!)
module "booking_client_secrets" {
  source = "../../modules/secrets"

  name_prefix = "${var.environment}/booking-client"

  secrets = {
    telegram-bot-token = {
      value       = var.telegram_bot_token
      description = "Telegram bot token"
    }
    api-base-url = {
      value       = "http://${module.booking_api_alb.alb_dns_name}"
      description = "Base URL for booking API (ALB endpoint)"
    }
    jwt-secret = {
      value       = var.jwt_secret
      description = "JWT signing secret (same as API)"
    }
  }

  tags = {
    Component = "Secrets"
    Service   = "booking-client"
  }

  depends_on = [module.booking_api_alb]
}

module "booking_api_service" {
  source = "../../modules/ecs-service"

  service_name       = "booking-api-${var.environment}"
  cluster_id         = module.ecs_cluster.cluster_id
  vpc_id             = var.vpc_id
  vpc_cidr           = data.aws_vpc.shared.cidr_block
  private_subnet_ids = var.private_subnet_ids

  image_url      = var.api_image_url
  image_tag      = var.api_image_tag
  container_name = "booking-api"
  container_port = var.api_container_port

  cpu           = var.api_cpu
  memory        = var.api_memory
  desired_count = var.api_desired_count

  environment_variables = {
    ENV         = var.environment
    ENVIRONMENT = var.environment
    PORT        = tostring(var.api_container_port)
    DB_HOST     = var.rds_address
    DB_PORT     = tostring(var.rds_port)
    DB_USER     = var.db_username
    DB_NAME     = var.db_name_prod
    DB_SSLMODE  = "require"
  }

  secrets = [
    {
      name       = "DB_PASSWORD"
      value_from = module.booking_api_secrets.secret_arns["db-password"]
    },
    {
      name       = "JWT_SECRET"
      value_from = module.booking_api_secrets.secret_arns["jwt-secret"]
    }
  ]

  target_group_arn      = module.booking_api_alb.target_group_arn
  alb_security_group_id = module.booking_api_alb.security_group_id

  assign_public_ip       = var.ecs_assign_public_ip
  enable_execute_command = var.enable_ecs_exec
  log_retention_days     = var.log_retention_days
  aws_region             = var.aws_region

  tags = {
    Component = "ECS-Service"
    Service   = "booking-api"
  }

  depends_on = [
    module.booking_api_alb,
    module.booking_api_secrets
  ]
}

# Allow ECS Service to access RDS
resource "aws_security_group_rule" "rds_from_api" {
  type                     = "ingress"
  from_port                = var.rds_port
  to_port                  = var.rds_port
  protocol                 = "tcp"
  source_security_group_id = module.booking_api_service.security_group_id
  security_group_id        = var.rds_security_group_id
  description              = "Allow booking-api ECS service to access RDS"
}

module "booking_client_service" {
  source = "../../modules/ecs-service"

  service_name       = "booking-client-${var.environment}"
  cluster_id         = module.ecs_cluster.cluster_id
  vpc_id             = var.vpc_id
  vpc_cidr           = data.aws_vpc.shared.cidr_block
  private_subnet_ids = var.private_subnet_ids

  image_url      = var.client_image_url
  image_tag      = var.client_image_tag
  container_name = "booking-client"
  container_port = null

  cpu           = var.client_cpu
  memory        = var.client_memory
  desired_count = var.client_desired_count

  environment_variables = {
    ENV = var.environment
  }

  secrets = [
    {
      name       = "TELEGRAM_BOT_TOKEN"
      value_from = module.booking_client_secrets.secret_arns["telegram-bot-token"]
    },
    {
      name       = "API_BASE_URL"
      value_from = module.booking_client_secrets.secret_arns["api-base-url"]
    },
    {
      name       = "JWT_SECRET"
      value_from = module.booking_client_secrets.secret_arns["jwt-secret"]
    }
  ]

  assign_public_ip       = var.ecs_assign_public_ip
  enable_execute_command = var.enable_ecs_exec
  log_retention_days     = var.log_retention_days
  aws_region             = var.aws_region

  tags = {
    Component = "ECS-Service"
    Service   = "booking-client"
  }

  depends_on = [
    module.booking_client_secrets,
    module.booking_api_service
  ]
}

# Allow booking-client to access RDS (if needed for migrations)
resource "aws_security_group_rule" "rds_from_client" {
  type                     = "ingress"
  from_port                = var.rds_port
  to_port                  = var.rds_port
  protocol                 = "tcp"
  source_security_group_id = module.booking_client_service.security_group_id
  security_group_id        = var.rds_security_group_id
  description              = "Allow booking-client ECS service to access RDS"
}

# Database Client Task Definition (for debugging and DB operations)
module "db_client" {
  source = "../../modules/db-client"

  task_name    = "booking-app-${var.environment}-db-client"
  image_url    = var.api_image_url
  image_tag    = var.api_image_tag
  cpu          = 256
  memory       = 512

  vpc_id                  = var.vpc_id
  rds_security_group_id   = var.rds_security_group_id
  db_port                 = var.rds_port

  environment_variables = {
    ENVIRONMENT = var.environment
    DB_HOST     = var.rds_address
    DB_PORT     = tostring(var.rds_port)
    DB_USER     = var.db_username
    DB_NAME     = var.db_name_prod
    DB_SSLMODE  = "require"
  }

  secrets = [
    {
      name       = "DB_PASSWORD"
      value_from = module.booking_api_secrets.secret_arns["db-password"]
    }
  ]

  log_retention_days = var.log_retention_days
  aws_region         = var.aws_region

  tags = {
    Component = "DB-Client"
    Service   = "booking-api"
  }
}

# Allow DB Client to access RDS
resource "aws_security_group_rule" "rds_from_db_client" {
  type                     = "ingress"
  from_port                = var.rds_port
  to_port                  = var.rds_port
  protocol                 = "tcp"
  source_security_group_id = module.db_client.security_group_id
  security_group_id        = var.rds_security_group_id
  description              = "Allow DB client to access RDS"
}

