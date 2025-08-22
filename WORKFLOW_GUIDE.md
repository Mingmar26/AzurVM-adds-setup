# GitHub Actions Workflow Guide

This guide explains how to use the GitHub Actions workflow for deploying your Azure Windows Server VM infrastructure.

## Overview

The workflow provides a single, unified pipeline that can deploy to both test and production environments with manual control over the deployment process.

## Workflow Features

### Manual Workflow Dispatch
- **Manual Control**: All deployments are triggered manually via GitHub Actions interface
- **Environment Selection**: Choose between `test` and `prod` environments
- **Action Selection**: Choose between `plan`, `apply`, and `destroy` actions
- **No Automatic Deployments**: No automatic triggers on push or pull requests

### Environment Protection & Secrets
- **Test Environment**: No approval required, immediate execution
- **Production Environment**: Requires manual approval before execution
- **Separate Credentials**: Uses different Azure service principals for each environment
- **Passwords in Secrets**: Admin passwords are read from GitHub Secrets

Required repository secrets:
- `AZURE_CREDENTIALS`
- `AZURE_CREDENTIALS_PROD`
- `WIN_ADMIN_PASSWORD_TEST`
- `WIN_ADMIN_PASSWORD_PROD`

## How to Use the Workflow

### Step 1: Navigate to GitHub Actions

1. Go to your GitHub repository
2. Click on the **Actions** tab
3. Find **Terraform Multi-Environment Deployment** workflow
4. Click **Run workflow** button

### Step 2: Configure Workflow Parameters

You'll see two dropdown options:

#### Environment Selection
- **test**: Deploy to test environment
  - Uses cost-optimized VM size (`Standard_B2s`)
  - Uses test network address space (`10.1.0.0/16`)
  - No approval required
  
- **prod**: Deploy to production environment
  - Uses production VM size (`Standard_D4s_v3`)
  - Uses production network address space (`10.0.0.0/16`)
  - **Requires manual approval**

#### Action Selection
- **plan**: 
  - Shows what changes will be made
  - Does not modify infrastructure
  - Safe to run anytime
  - Results are commented on the commit

- **apply**:
  - Creates or updates infrastructure
  - **Irreversible changes**
  - Always runs plan first
  - Shows connection information after completion

- **destroy**:
  - **Removes all infrastructure**
  - **Permanent deletion**
  - Use with extreme caution
  - Requires confirmation

### Step 3: Execute Workflow

1. Select your desired environment and action
2. Click **Run workflow**
3. For production deployments, wait for approval notification
4. Monitor the workflow execution in the Actions tab

## Workflow Outputs

### Plan Results
- Detailed plan output showing changes
- Commented on the commit for easy review
- No infrastructure changes

### Apply Results
- Terraform outputs with connection information
- Public IP address for RDP connection
- Username and connection instructions
- Summary in workflow run and commit comment

### Destroy Results
- Confirmation that all resources have been removed
- No outputs (infrastructure is destroyed)

## Environment-Specific Configurations

### Test Environment
```
Resource Group: rg-windows-server-test
VM Size: Standard_B2s (2 vCPUs, 4GB RAM)
Network: 10.1.0.0/16
State Storage: stterraformstatetest
Azure Credentials: AZURE_CREDENTIALS
```

### Production Environment
```
Resource Group: rg-windows-server-prod
VM Size: Standard_D4s_v3 (4 vCPUs, 16GB RAM)
Network: 10.0.0.0/16
State Storage: stterraformstateprod
Azure Credentials: AZURE_CREDENTIALS_PROD
```

## Best Practices

### 1. Always Plan First
- Run `plan` action before `apply` to review changes
- Especially important for production deployments

### 2. Test Environment First
- Test changes in test environment first
- Validate functionality before production deployment

### 3. Production Approvals
- Production deployments require approval from designated reviewers
- Ensure proper review process is followed

### 4. IP Whitelist Management
- Update IP addresses in environment-specific tfvars files
- Use plan action to verify IP changes before applying

### 5. Monitoring
- Monitor workflow executions in Actions tab
- Review commit comments for deployment results
- Check Azure portal for resource status

## Troubleshooting

### Common Issues

1. **Workflow Fails to Start**
   - Check if required secrets are configured
   - Verify Azure credentials are valid

2. **Backend Initialization Fails**
   - Ensure storage accounts are created (see BACKEND_SETUP.md)
   - Verify storage account names in backend.tf files

3. **Apply Fails**
   - Check plan output for errors
   - Verify Azure permissions
   - Check for resource naming conflicts

4. **Production Approval Timeout**
   - Check if reviewers are properly configured
   - Contact repository administrators

### Getting Help

1. Check workflow run logs in Actions tab
2. Review Terraform error messages in log output
3. Verify Azure resource quotas and permissions
4. Check BACKEND_SETUP.md for backend configuration issues

## Security Considerations

- Production deployments require approval
- Separate service principals for each environment
- All actions are logged and auditable
- State files are stored in separate Azure storage accounts
- IP whitelisting restricts RDP access

## Cost Management

- Test environment uses smaller VM sizes to reduce costs
- Consider destroying test resources when not needed
- Monitor Azure costs for both environments
- Use Azure budgets and alerts for cost control
