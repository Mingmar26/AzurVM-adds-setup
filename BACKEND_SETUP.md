# Azure Backend Storage Setup Guide

This guide explains how to set up the Azure storage accounts for Terraform state management for both test and production environments.

## Prerequisites

- Azure CLI installed and authenticated
- Azure subscription with sufficient permissions
- Terraform installed

## Backend Storage Accounts

You need to create two separate storage accounts for state management:

### 1. Test Environment Backend

**Storage Account**: `stterraformstatetest`
**Resource Group**: `rg-terraform-state-test`
**Container**: `tfstate`
**State File**: `windows-server-test.tfstate`

### 2. Production Environment Backend

**Storage Account**: `stterraformstateprod`
**Resource Group**: `rg-terraform-state-prod`
**Container**: `tfstate`
**State File**: `windows-server-prod.tfstate`

## Setup Scripts

### Create Test Environment Backend

```bash
#!/bin/bash

# Variables for test environment
RESOURCE_GROUP="rg-terraform-state-test"
STORAGE_ACCOUNT="stterraformstatetest"
CONTAINER="tfstate"
LOCATION="East US"

# Create resource group
az group create --name $RESOURCE_GROUP --location "$LOCATION"

# Create storage account
az storage account create \
  --resource-group $RESOURCE_GROUP \
  --name $STORAGE_ACCOUNT \
  --sku Standard_LRS \
  --encryption-services blob

# Get storage account key
ACCOUNT_KEY=$(az storage account keys list --resource-group $RESOURCE_GROUP --account-name $STORAGE_ACCOUNT --query '[0].value' -o tsv)

# Create blob container
az storage container create \
  --name $CONTAINER \
  --account-name $STORAGE_ACCOUNT \
  --account-key $ACCOUNT_KEY

echo "Test environment backend created successfully!"
echo "Storage Account: $STORAGE_ACCOUNT"
echo "Resource Group: $RESOURCE_GROUP"
echo "Container: $CONTAINER"
```

### Create Production Environment Backend

```bash
#!/bin/bash

# Variables for production environment
RESOURCE_GROUP="rg-terraform-state-prod"
STORAGE_ACCOUNT="stterraformstateprod"
CONTAINER="tfstate"
LOCATION="East US"

# Create resource group
az group create --name $RESOURCE_GROUP --location "$LOCATION"

# Create storage account
az storage account create \
  --resource-group $RESOURCE_GROUP \
  --name $STORAGE_ACCOUNT \
  --sku Standard_LRS \
  --encryption-services blob

# Get storage account key
ACCOUNT_KEY=$(az storage account keys list --resource-group $RESOURCE_GROUP --account-name $STORAGE_ACCOUNT --query '[0].value' -o tsv)

# Create blob container
az storage container create \
  --name $CONTAINER \
  --account-name $STORAGE_ACCOUNT \
  --account-key $ACCOUNT_KEY

echo "Production environment backend created successfully!"
echo "Storage Account: $STORAGE_ACCOUNT"
echo "Resource Group: $RESOURCE_GROUP"
echo "Container: $CONTAINER"
```

## Manual Setup Steps

If you prefer to create the storage accounts manually:

### 1. Create Resource Groups

```bash
# Test environment
az group create --name rg-terraform-state-test --location "East US"

# Production environment
az group create --name rg-terraform-state-prod --location "East US"
```

### 2. Create Storage Accounts

```bash
# Test environment
az storage account create \
  --resource-group rg-terraform-state-test \
  --name stterraformstatetest \
  --sku Standard_LRS \
  --encryption-services blob

# Production environment
az storage account create \
  --resource-group rg-terraform-state-prod \
  --name stterraformstateprod \
  --sku Standard_LRS \
  --encryption-services blob
```

### 3. Create Blob Containers

```bash
# Test environment
az storage container create \
  --name tfstate \
  --account-name stterraformstatetest

# Production environment
az storage container create \
  --name tfstate \
  --account-name stterraformstateprod
```

## GitHub Secrets Setup

After creating the storage accounts, you need to set up GitHub secrets for authentication:

### 1. Create Service Principal

```bash
# Create service principal for GitHub Actions
az ad sp create-for-rbac --name "terraform-github-actions" --role contributor \
  --scopes /subscriptions/YOUR_SUBSCRIPTION_ID \
  --sdk-auth
```

### 2. Add GitHub Secrets

In your GitHub repository, go to Settings > Secrets and variables > Actions, and add:

- **AZURE_CREDENTIALS**: The JSON output from the service principal creation (for test environment)
- **AZURE_CREDENTIALS_PROD**: The JSON output from the service principal creation (for production environment)

## Verification

To verify the backend setup:

```bash
# Test environment
cd environments/test
terraform init -backend-config=../environments/test/backend.tf
terraform plan -var-file=../environments/test/terraform.tfvars

# Production environment
cd environments/prod
terraform init -backend-config=../environments/prod/backend.tf
terraform plan -var-file=../environments/prod/terraform.tfvars
```

## Security Considerations

1. **Access Control**: Use Azure RBAC to restrict access to storage accounts
2. **Encryption**: Storage accounts are encrypted by default
3. **Network Security**: Consider using private endpoints for production
4. **Backup**: Enable soft delete for blob containers
5. **Monitoring**: Set up alerts for storage account access

## Cost Optimization

- Use Standard_LRS for cost-effective storage
- Consider lifecycle management policies
- Monitor storage usage and costs regularly
