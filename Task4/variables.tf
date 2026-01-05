# Variables for the Future 2.0 infrastructure deployment

variable "region" {
  description = "The cloud region to deploy resources in"
  type        = string
 default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "future20"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr_blocks" {
  description = "CIDR blocks for subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "instance_type" {
  description = "Instance type for VMs"
  type        = string
  default     = "t3.medium"
}

variable "vm_count" {
  description = "Number of VMs to create for each service"
  type        = number
  default     = 1
}

variable "disk_size_gb" {
  description = "Size of disks in GB"
  type        = number
  default     = 100
}

variable "enable_nat_gateway" {
  description = "Whether to enable NAT gateway for outbound traffic"
  type        = bool
  default     = true
}

variable "docker_image_tag" {
  description = "Docker image tag for Terraform"
  type        = string
  default     = "1.6.0"
}

variable "data_lake_storage_size" {
  description = "Storage size for Data Lake in GB"
  type        = number
  default     = 500
}

variable "financial_dwh_storage_size" {
  description = "Storage size for Financial DWH in GB"
  type        = number
  default     = 20
}

variable "medical_dwh_storage_size" {
 description = "Storage size for Medical DWH in GB"
  type        = number
  default     = 200
}

variable "enable_monitoring" {
  description = "Whether to enable monitoring for the infrastructure"
  type        = bool
  default     = true
}

variable "enable_backup" {
  description = "Whether to enable backup for the infrastructure"
  type        = bool
  default     = true
}