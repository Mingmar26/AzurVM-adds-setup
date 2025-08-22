# Azure Windows Server VM with RDP IP Whitelisting

This Terraform configuration deploys a Windows Server 2019 virtual machine in Azure with RDP access restricted to whitelisted IP addresses only.

## Features

- **Windows Server 2019 Datacenter** VM
- **RDP access restricted** to whitelisted IP addresses only
- **Network Security Group** with strict firewall rules
- **Windows Defender** antivirus protection
- **Automatic updates** enabled
- **Multi-environment support** (test and production)
- **GitHub Actions deployment** with manual workflow dispatch
- **Environment-specific configurations** and state management
- **Manual approval required** for production deployments

## Prerequisites

1. **Azure CLI** installed and authenticated
2. **Terraform** installed (version >= 1.0)
3. **Azure subscription** with sufficient permissions

## Quick Start

### 1. Clone or download this repository

### 2. Set up Azure Backend Storage

Follow the instructions in [BACKEND_SETUP.md](BACKEND_SETUP.md) to create the required Azure storage accounts for Terraform state management.

### 3. Configure your variables

For local development, edit `terraform.tfvars` and update the following:

For environment-specific deployments, edit the appropriate files:
- `environments/test/terraform.tfvars` for test environment
- `environments/prod/terraform.tfvars` for production environment

```hcl
# Change the admin password to a secure password
admin_password = "YourSecurePassword123!"

# Add your actual IP addresses to the whitelist
whitelisted_ips = [
  "YOUR_ACTUAL_IP/32",  # Replace with your real IP
  "ANOTHER_IP/32",      # Add more IPs if needed
]
```

**To find your public IP address:**
- Visit: https://whatismyipaddress.com/
- Or run: `curl ifconfig.me`

### 4. Set up GitHub Secrets

Add the following secrets to your GitHub repository (Settings > Secrets and variables > Actions):

- `AZURE_CREDENTIALS`: Service principal credentials for test environment
- `AZURE_CREDENTIALS_PROD`: Service principal credentials for production environment
- `WIN_ADMIN_PASSWORD_TEST`: Windows admin password for test VM
- `WIN_ADMIN_PASSWORD_PROD`: Windows admin password for prod VM

### 5. Deploy via GitHub Actions

The infrastructure is deployed manually via GitHub Actions workflow dispatch:

1. Go to your GitHub repository
2. Click on **Actions** tab
3. Select **Terraform Multi-Environment Deployment** workflow
4. Click **Run workflow**
5. Choose:
   - **Environment**: `test` or `prod`
   - **Action**: `plan`, `apply`, or `destroy`
6. Click **Run workflow** to start the deployment

**Environment Protection**: Production deployments require manual approval before execution.

For detailed workflow usage instructions, see [WORKFLOW_GUIDE.md](WORKFLOW_GUIDE.md).

### 6. Local Development (Optional)

For local development and testing:

```bash
# Test environment
export TF_VAR_admin_password="$WIN_ADMIN_PASSWORD_TEST"
terraform init -backend-config=environments/test/backend.tf
terraform plan -var-file=environments/test/terraform.tfvars
terraform apply -var-file=environments/test/terraform.tfvars

# Production environment
export TF_VAR_admin_password="$WIN_ADMIN_PASSWORD_PROD"
terraform init -backend-config=environments/prod/backend.tf
terraform plan -var-file=environments/prod/terraform.tfvars
terraform apply -var-file=environments/prod/terraform.tfvars
```

### 6. Connect to your VM

After deployment, Terraform will output the connection information. Use an RDP client to connect:

- **IP Address**: The public IP shown in the output
- **Port**: 3389
- **Username**: azureuser (or as configured)
- **Password**: The password you set in terraform.tfvars

## File Structure

```
├── main.tf                           # Main configuration and provider setup
├── variables.tf                      # Variable definitions
├── terraform.tfvars                  # Variable values (including whitelisted IPs)
├── network.tf                        # Virtual network and subnet configuration
├── security.tf                       # Network security groups and firewall rules
├── vm.tf                            # Virtual machine configuration
├── outputs.tf                       # Output values
├── .github/workflows/               # GitHub Actions workflows
│   └── terraform-deploy.yml         # Multi-environment deployment pipeline
├── environments/                    # Environment-specific configurations
│   ├── test/
│   │   ├── backend.tf               # Test environment backend config
│   │   └── terraform.tfvars         # Test environment variables
│   └── prod/
│       ├── backend.tf               # Production environment backend config
│       └── terraform.tfvars         # Production environment variables
├── BACKEND_SETUP.md                 # Backend storage setup guide
├── WORKFLOW_GUIDE.md                # GitHub Actions workflow usage guide
└── README.md                        # This file
```

## Security Features

### Network Security Group Rules

1. **Allow RDP (Port 3389)** - Only from whitelisted IP addresses
2. **Deny All Inbound** - Blocks all other inbound traffic
3. **Allow All Outbound** - Permits all outbound traffic

### VM Security

- Windows Defender antivirus enabled
- Automatic updates configured
- Boot diagnostics enabled
- Standard security best practices applied

## GitHub Actions Workflow Features

### Workflow Options

The single workflow supports three actions:

1. **Plan** - Shows what changes will be made without applying them
2. **Apply** - Creates or updates the infrastructure
3. **Destroy** - Removes all infrastructure

### Environment Selection

- **Test Environment**: Cost-optimized with smaller VM size (`Standard_B2s`)
- **Production Environment**: Production-ready with larger VM size (`Standard_D4s_v3`)

### Security Features

- Production deployments require manual approval
- Separate Azure credentials for each environment
- Plan output is commented on commits for review
- Apply results show connection information
- All actions are logged and traceable

## Adding/Removing IP Addresses

To modify the whitelisted IP addresses:

1. Edit the appropriate environment file:
   - `environments/test/terraform.tfvars` for test environment
   - `environments/prod/terraform.tfvars` for production environment
2. Update the `whitelisted_ips` list
3. Run the workflow with **Plan** action to review changes
4. Run the workflow with **Apply** action to apply changes

Example:
```hcl
whitelisted_ips = [
  "203.0.113.1/32",    # Your office IP
  "198.51.100.1/32",   # Your home IP
  "192.0.2.1/32",      # Another location
]
```

## Cost Optimization

The default VM size is `Standard_D2s_v3` which provides:
- 2 vCPUs
- 8 GB RAM
- Suitable for development/testing

For production workloads, consider:
- `Standard_D4s_v3` for more resources
- `Standard_B2s` for cost optimization (burstable)
- Reserved instances for long-term cost savings

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will permanently delete all created resources.

## Troubleshooting

### Common Issues

1. **Authentication Error**: Ensure Azure CLI is logged in
   ```bash
   az login
   ```

2. **Permission Error**: Verify you have Contributor or Owner role on the subscription

3. **RDP Connection Failed**: 
   - Check if your IP is in the whitelist
   - Verify the VM is running
   - Check network security group rules

4. **Password Complexity**: Ensure the admin password meets Azure requirements:
   - At least 12 characters
   - Contains uppercase, lowercase, numbers, and special characters

### Getting Help

- Check Azure VM troubleshooting guide
- Review Terraform logs for detailed error messages
- Verify network security group rules in Azure portal

## Contributing

Feel free to submit issues and enhancement requests!

## License

This project is licensed under the MIT License.
