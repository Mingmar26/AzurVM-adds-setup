# Backend configuration for test environment
# This file is used by GitHub Actions to configure the Azure backend
resource_group_name  = "rg-terraform-state-test"
storage_account_name = "stterraformstatetest"
container_name       = "tfstate"
key                  = "windows-server-test.tfstate"
