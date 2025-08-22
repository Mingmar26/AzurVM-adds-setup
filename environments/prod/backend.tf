# Backend configuration for production environment
# This file is used by GitHub Actions to configure the Azure backend
resource_group_name  = "tg-resource-group"
storage_account_name = "testtfazuredeployment"
container_name       = "adds-tf"
key                  = "windows-server-prod.tfstate"
