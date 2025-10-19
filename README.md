# Booking App Deployments

This directory contains Terraform configurations for deploying the Booking App infrastructure on AWS.

## Architecture Overview

The application follows a microservices architecture deployed on AWS ECS Fargate with the following components:

### Infrastructure Components

```
Internet → ALB → ECS Fargate Tasks → RDS PostgreSQL
```

#### 1. Application Load Balancer (ALB)
- **Purpose**: Entry point for external traffic
- **Location**: Public subnets
- **Ports**: 80 (HTTP), 443 (HTTPS)
- **Health Check**: `/health` endpoint
- **Target Type**: IP (for Fargate)

#### 2. ECS Cluster
- **Type**: Fargate (serverless containers)
- **Services**:
  - `booking-api`: Main API service
  - `booking-client`: Telegram bot service
- **Networking**: Private subnets with public IP assignment

#### 3. Database
- **Type**: RDS PostgreSQL (shared infrastructure)
- **Location**: Private subnets
- **Access**: Only from ECS services via security groups

#### 4. Security Groups
- **ALB Security Group**: Allows HTTP/HTTPS from internet
- **ECS Security Groups**: Allow traffic from ALB and VPC
- **RDS Security Group**: Allows PostgreSQL access from ECS services

#### 5. Secrets Management
- **Service**: AWS Secrets Manager
- **Secrets**:
  - Database passwords
  - JWT signing secrets
  - Telegram bot tokens
  - API base URLs

### Network Architecture

```
┌─────────────────┐    ┌─────────────────┐
│   Internet      │    │   Public Subnets│
│                 │───▶│   (ALB)         │
└─────────────────┘    └─────────────────┘
                                │
                                ▼
                       ┌─────────────────┐
                       │  Private Subnets│
                       │  (ECS Tasks)    │
                       └─────────────────┘
                                │
                                ▼
                       ┌─────────────────┐
                       │  Private Subnets│
                       │  (RDS)          │
                       └─────────────────┘
```

## Directory Structure

```
terraform/
├── environments/
│   ├── dev/                 # Development environment
│   └── prod/                # Production environment
├── modules/
│   ├── alb/                 # Application Load Balancer
│   ├── ecs-cluster/         # ECS Cluster
│   ├── ecs-service/         # ECS Service and Task Definition
│   ├── db-migration/        # Database migration tasks
│   └── secrets/             # Secrets Manager
└── shared/                  # Shared infrastructure (VPC, RDS)
```

## Services

### Booking API
- **Container**: Go application
- **Port**: 8080
- **Health Check**: `/health`
- **Features**:
  - REST API endpoints
  - Database migrations
  - JWT authentication
  - ECS Exec support for debugging

### Booking Client
- **Container**: Go application (Telegram bot)
- **Port**: 8080
- **Features**:
  - Telegram bot integration
  - API communication
  - User interaction handling

## Deployment

### Prerequisites
- AWS CLI configured
- Terraform >= 1.0
- Docker (for building images)

### Development Environment
```bash
cd terraform/environments/dev
terraform init
terraform plan
terraform apply
```

### Production Environment
```bash
cd terraform/environments/prod
terraform init
terraform plan
terraform apply
```

## Environment Variables

### API Service
- `DB_HOST`: RDS endpoint
- `DB_PORT`: Database port (5432)
- `DB_USER`: Database username
- `DB_PASSWORD`: Database password (from Secrets Manager)
- `DB_NAME`: Database name
- `JWT_SECRET`: JWT signing secret (from Secrets Manager)
- `SERVER_HOST`: Server bind address (0.0.0.0)
- `SERVER_PORT`: Server port (8080)

### Client Service
- `API_BASE_URL`: API endpoint URL (from Secrets Manager)
- `JWT_SECRET`: JWT signing secret (from Secrets Manager)
- `TELEGRAM_BOT_TOKEN`: Telegram bot token (from Secrets Manager)

## Database Migrations

Migrations are handled by a separate ECS task definition:

```bash
# Run migrations up
make migrate-dev-up

# Run migrations down
make migrate-dev-down

# Force migration version
make migrate-dev-force
```

## Monitoring and Debugging

### ECS Exec
Interactive access to running containers:

```bash
# Connect to API container
make db-exec

# Connect to client container
make client-exec
```

### Logs
- **API Logs**: `/ecs/booking-api-dev`
- **Client Logs**: `/ecs/booking-client-dev`
- **Migration Logs**: `/ecs/booking-app-dev-db-migration`

### Health Checks
- **API Health**: `GET /health`
- **ALB Health**: Configured to check `/health` endpoint

## Security

- All services run in private subnets
- Database access restricted to ECS services only
- Secrets stored in AWS Secrets Manager
- Security groups follow least privilege principle
- ALB handles SSL termination

## Scaling

- ECS Fargate auto-scaling based on CPU/Memory
- ALB distributes load across multiple tasks
- Database connection pooling configured
- Log retention: 7 days (configurable)

## Cost Optimization

- Fargate Spot instances for non-critical workloads
- ALB deletion protection disabled for dev
- Log retention limited to 7 days
- Minimal resource allocation for development
