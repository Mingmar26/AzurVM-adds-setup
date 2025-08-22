# Backend configuration for production environment
# This file is used by GitHub Actions to configure the Azure backend
resource_group_name  = "rg-terraform-state-prod"
storage_account_name = "stterraformstateprod"
container_name       = "tfstate"
key                  = "windows-server-prod.tfstate"
