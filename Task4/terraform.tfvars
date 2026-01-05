# Variable values for the Future 2.0 infrastructure deployment

project_name = "future20"
environment = "dev"
region = "us-east-1"
vpc_cidr_block = "10.0.0.0/16"
subnet_cidr_blocks = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
instance_type = "t3.medium"
vm_count = 1
disk_size_gb = 100
enable_nat_gateway = true
docker_image_tag = "1.6.0"
data_lake_storage_size = 500
financial_dwh_storage_size = 20
medical_dwh_storage_size = 200
enable_monitoring = true
enable_backup = true