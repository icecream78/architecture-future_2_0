terraform {
  required_version = ">= 1.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = ">= 3.0.0"
    }
  }
}

# Docker provider configuration for Lima on macOS
provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# Docker images for different services
resource "docker_image" "nginx" {
  name = "nginx:alpine"
}

resource "docker_image" "postgres" {
  name = "postgres:15-alpine"
}

resource "docker_image" "python" {
  name = "python:3.11-slim"
}

resource "docker_image" "redis" {
  name = "redis:alpine"
}

resource "docker_image" "metabase" {
  name = "metabase/metabase:latest"
}

# Create a VPC equivalent using Docker bridge network
resource "docker_network" "vpc" {
  name   = "${var.project_name}-vpc"
  driver = "bridge"
}

# Storage volumes for persistent data
resource "docker_volume" "data_lake" {
  name = "data-lake-storage"
}

resource "docker_volume" "financial_dwh" {
  name = "financial-dwh-storage"
}

resource "docker_volume" "medical_dwh" {
  name = "medical-dwh-storage"
}

# Data Lake container (using nginx as web server)
resource "docker_container" "data_lake" {
  name  = "data-lake"
  image = docker_image.nginx.name

  command = ["nginx", "-g", "daemon off;"]

  networks_advanced {
    name = docker_network.vpc.name
  }

  volumes {
    volume_name    = docker_volume.data_lake.name
    container_path = "/usr/share/nginx/html"
  }

  ports {
    internal = 80
    external = 8001
  }

  restart = "unless-stopped"
}

# Financial DWH container (PostgreSQL)
resource "docker_container" "financial_dwh" {
  name  = "financial-dwh"
  image = docker_image.postgres.name

  env = [
    "POSTGRES_DB=financial",
    "POSTGRES_USER=admin",
    "POSTGRES_PASSWORD=password"
  ]

  networks_advanced {
    name = docker_network.vpc.name
  }

  volumes {
    volume_name    = docker_volume.financial_dwh.name
    container_path = "/var/lib/postgresql/data"
  }

  ports {
    internal = 5432
    external = 5433
  }

  restart = "unless-stopped"
}

# Medical DWH container (PostgreSQL)
resource "docker_container" "medical_dwh" {
  name  = "medical-dwh"
  image = docker_image.postgres.name

  env = [
    "POSTGRES_DB=medical",
    "POSTGRES_USER=admin",
    "POSTGRES_PASSWORD=password"
  ]

  networks_advanced {
    name = docker_network.vpc.name
  }

  volumes {
    volume_name    = docker_volume.medical_dwh.name
    container_path = "/var/lib/postgresql/data"
  }

  ports {
    internal = 5432
    external = 5434
  }

  restart = "unless-stopped"
}

# Event Bus container (Redis)
resource "docker_container" "event_bus" {
  name = "event-bus"
  image = docker_image.redis.name

  command = ["redis-server", "--appendonly", "yes"]

  networks_advanced {
    name = docker_network.vpc.name
  }

  ports {
    internal = 6379
    external = 6379
  }

  restart = "unless-stopped"
}

# API Gateway container (nginx)
resource "docker_container" "api_gateway" {
  name = "api-gateway"
  image = docker_image.nginx.name

  command = ["nginx", "-g", "daemon off;"]

  networks_advanced {
    name = docker_network.vpc.name
  }

  ports {
    internal = 80
    external = 8080
  }

  restart = "unless-stopped"
}

# Financial Services container (Python HTTP server)
resource "docker_container" "financial_services" {
  name  = "financial-services"
  image = docker_image.python.name

  command = ["python3", "-m", "http.server", "8080"]

  networks_advanced {
    name = docker_network.vpc.name
  }

  ports {
    internal = 8080
    external = 8081
  }

  restart = "unless-stopped"
}

# AI Services container (Python HTTP server)
resource "docker_container" "ai_services" {
  name = "ai-services"
  image = docker_image.python.name

  command = ["python3", "-m", "http.server", "8000"]

  networks_advanced {
    name = docker_network.vpc.name
  }

  ports {
    internal = 8000
    external = 8002
  }

  restart = "unless-stopped"
}

# Data Portal container (nginx)
resource "docker_container" "data_portal" {
  name = "data-portal"
  image = docker_image.nginx.name

  command = ["nginx", "-g", "daemon off;"]

  networks_advanced {
    name = docker_network.vpc.name
  }

  ports {
    internal = 80
    external = 8003
  }

  restart = "unless-stopped"
}

# BI Tool container (Metabase)
resource "docker_container" "bi_tool" {
  name = "bi-tool"
  image = docker_image.metabase.name

  env = [
    "MB_DB_TYPE=postgres",
    "MB_DB_DBNAME=metabase",
    "MB_DB_PORT=5432",
    "MB_DB_HOST=financial-dwh",
    "MB_DB_USER=admin",
    "MB_DB_PASS=password"
  ]

  networks_advanced {
    name = docker_network.vpc.name
  }

  ports {
    internal = 3000
    external = 3000
  }

  depends_on = [docker_container.financial_dwh]
  restart = "unless-stopped"
}

# NAT Gateway container (nginx as reverse proxy)
resource "docker_container" "nat_gateway" {
  name = "nat-gateway"
  image = docker_image.nginx.name

  command = ["nginx", "-g", "daemon off;"]

  networks_advanced {
    name = docker_network.vpc.name
  }

  ports {
    internal = 80
    external = 80
  }

  restart = "unless-stopped"
}

# Outputs to display connection information
output "services_endpoints" {
  value = {
    data_lake         = "http://localhost:8001"
    financial_dwh     = "localhost:5433"
    medical_dwh       = "localhost:5434"
    event_bus         = "localhost:6379"
    api_gateway       = "http://localhost:8080"
    financial_services = "http://localhost:8081"
    ai_services       = "http://localhost:8002"
    data_portal       = "http://localhost:8003"
    bi_tool           = "http://localhost:3000"
    nat_gateway       = "http://localhost:80"
  }
  description = "Connection endpoints for all services"
}

output "network_name" {
  value       = docker_network.vpc.name
  description = "Docker network name for VPC simulation"
}

output "container_status" {
  value = [
    docker_container.data_lake.name,
    docker_container.financial_dwh.name,
    docker_container.medical_dwh.name,
    docker_container.event_bus.name,
    docker_container.api_gateway.name,
    docker_container.financial_services.name,
    docker_container.ai_services.name,
    docker_container.data_portal.name,
    docker_container.bi_tool.name,
    docker_container.nat_gateway.name
  ]
  description = "List of all created containers"
}