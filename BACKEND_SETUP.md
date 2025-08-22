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
  --name adds-tf \
  --account-name testtfazuredeployment
```

### 4. Assign Storage Permissions to Service Principals

```bash
# Get your service principal IDs (replace with actual IDs)
TEST_SP_ID="your-test-service-principal-id"
PROD_SP_ID="your-production-service-principal-id"

# Assign Storage Blob Data Contributor role for test environment
az role assignment create \
  --assignee $TEST_SP_ID \
  --role "Storage Blob Data Contributor" \
  --scope "/subscriptions/YOUR_SUBSCRIPTION_ID/resourceGroups/rg-terraform-state-test/providers/Microsoft.Storage/storageAccounts/stterraformstatetest"

# Assign Storage Blob Data Contributor role for production environment
az role assignment create \
  --assignee $PROD_SP_ID \
  --role "Storage Blob Data Contributor" \
  --scope "/subscriptions/YOUR_SUBSCRIPTION_ID/resourceGroups/YOUR_RESOURCE_GROUP/providers/Microsoft.Storage/storageAccounts/testtfazuredeployment"
```

## GitHub Secrets Setup

After creating the storage accounts, you need to set up GitHub secrets for authentication:

### 1. Get Your Subscription ID

First, get your Azure subscription ID:

```bash
az account show --query id -o tsv
```

(Optional) Set it explicitly if you have multiple subscriptions:
```bash
az account set --subscription "<SUBSCRIPTION_ID>"
```

### 2. Create Service Principals

Create service principals for both environments and save the JSON output:

#### Test Environment Service Principal
```bash
az ad sp create-for-rbac \
  --name "terraform-github-actions-test" \
  --role Contributor \
  --scopes /subscriptions/<SUBSCRIPTION_ID> \
  --sdk-auth > sp-test.json

# View the JSON output
cat sp-test.json
```

#### Production Environment Service Principal
```bash
az ad sp create-for-rbac \
  --name "terraform-github-actions-prod" \
  --role Contributor \
  --scopes /subscriptions/<SUBSCRIPTION_ID> \
  --sdk-auth > sp-prod.json

# View the JSON output
cat sp-prod.json
```

### 3. Grant Storage Permissions

Get the service principal app IDs:
```bash
TEST_APPID=$(jq -r '.clientId' sp-test.json)
PROD_APPID=$(jq -r '.clientId' sp-prod.json)
```

#### Test Storage Account Permissions
```bash
# Get test storage account ID
TEST_SA_ID=$(az storage account show \
  --name stterraformstatetest \
  --resource-group rg-terraform-state-test \
  --query id -o tsv)

# Assign Storage Blob Data Contributor role
az role assignment create \
  --assignee $TEST_APPID \
  --role "Storage Blob Data Contributor" \
  --scope $TEST_SA_ID
```

#### Production Storage Account Permissions
```bash
# Get production storage account ID
PROD_SA_ID=$(az storage account show \
  --name testtfazuredeployment \
  --resource-group tg-resource-group \
  --query id -o tsv)

# Assign Storage Blob Data Contributor role
az role assignment create \
  --assignee $PROD_APPID \
  --role "Storage Blob Data Contributor" \
  --scope $PROD_SA_ID
```

### 4. Add GitHub Secrets

In your GitHub repository, go to Settings > Secrets and variables > Actions, and add:

- **AZURE_CREDENTIALS**: Copy the entire JSON content from `sp-test.json`
- **AZURE_CREDENTIALS_PROD**: Copy the entire JSON content from `sp-prod.json`
- **WIN_ADMIN_PASSWORD_TEST**: Windows admin password for test VM
- **WIN_ADMIN_PASSWORD_PROD**: Windows admin password for production VM

### 5. Service Principal Permissions Summary

Your service principals will have:
- **Contributor** role on the subscription (for resource creation)
- **Storage Blob Data Contributor** role on the respective storage accounts (for state management)

## Verification

To verify the backend setup:

```bash
# Test environment
export TF_VAR_admin_password="your-test-admin-password"
cd environments/test
terraform init -backend-config=../environments/test/backend.tf
terraform plan -var-file=../environments/test/terraform.tfvars

# Production environment
export TF_VAR_admin_password="your-prod-admin-password"
cd environments/prod
terraform init -backend-config=../environments/prod/backend.tf
terraform plan -var-file=../environments/prod/terraform.tfvars
```

**Note**: Replace `your-test-admin-password` and `your-prod-admin-password` with your actual Windows admin passwords.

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
