terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "shared"
      ManagedBy   = "Terraform"
    }
  }
}

# VPC Module (shared for dev and prod)
module "vpc" {
  source = "../../modules/vpc"

  vpc_name           = "${var.project_name}-shared"
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway

  tags = {
    Component = "VPC"
  }
}

# ECR Repositories
module "ecr" {
  source = "../../modules/ecr"

  repository_names         = var.ecr_repository_names
  image_retention_count    = var.ecr_image_retention_count
  untagged_retention_days  = var.ecr_untagged_retention_days
  scan_on_push            = true

  tags = {
    Component = "ECR"
  }
}

# RDS PostgreSQL (shared for dev and prod)
module "rds" {
  source = "../../modules/rds"

  identifier  = "${var.project_name}-shared-postgres"
  vpc_id      = module.vpc.vpc_id
  subnet_ids  = module.vpc.private_subnet_ids

  postgres_version       = var.postgres_version
  postgres_major_version = var.postgres_major_version
  instance_class         = var.db_instance_class
  allocated_storage      = var.db_allocated_storage
  storage_encrypted      = var.db_storage_encrypted

  database_name   = var.db_name
  master_username = var.db_username
  master_password = var.db_password

  multi_az                  = var.db_multi_az
  backup_retention_period   = var.db_backup_retention_period
  deletion_protection       = var.db_deletion_protection
  skip_final_snapshot       = var.db_skip_final_snapshot
  monitoring_interval       = var.db_monitoring_interval
  performance_insights_enabled = var.db_performance_insights_enabled

  allowed_cidr_blocks = [module.vpc.vpc_cidr]

  tags = {
    Component = "RDS"
  }

  depends_on = [module.vpc]
}
