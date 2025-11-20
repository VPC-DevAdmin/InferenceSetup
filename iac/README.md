# Dell Server Infrastructure as Code

This directory contains Terraform configurations for managing Dell PowerEdge servers via Redfish API (iDRAC).

## Overview

This Infrastructure as Code (IaC) setup allows you to:
- Query server state (boot configuration, network settings, BIOS)
- Manage server power state
- Configure boot options
- Mount virtual media for OS installation
- Automate server provisioning

## Prerequisites

- **Terraform**: v1.0 or higher ([Download](https://www.terraform.io/downloads))
- **Dell Server**: PowerEdge with iDRAC 8 or higher
- **Network Access**: Connectivity to iDRAC management interface
- **Credentials**: iDRAC admin username and password

## Quick Start

### 1. Configure iDRAC Credentials

Set credentials one of two ways:

**Option A – `terraform.tfvars` (default)**
Edit `iac/os/ubuntu/terraform.tfvars` and update:

```hcl
idrac_endpoint     = "https://YOUR_IDRAC_IP"
idrac_user         = "root"
idrac_password     = "your_password"
idrac_ssl_insecure = true
```

**Option B – Environment variables**

```bash
export TF_VAR_idrac_endpoint="https://YOUR_IDRAC_IP"
export TF_VAR_idrac_user="root"
export TF_VAR_idrac_password='your_password'
export TF_VAR_idrac_ssl_insecure=true
```

### 2. Mount the Ubuntu ISO

```bash
cd iac/os/ubuntu
export IDRAC_IP=YOUR_IDRAC_IP
export IDRAC_USER=root
export IDRAC_PASS=your_password
./mount-iso.sh
```

The script is idempotent—if the ISO is already mounted it will report and exit.

### 3. Initialize and Apply Terraform

```bash
cd iac/os/ubuntu
terraform init
terraform apply
```

### 4. Verify Installation (optional)

After installation completes you can confirm state via:

```bash
./verify-installation.sh
```

## Deployment Workflow

**Out-of-band (OS preparation)**
- Use the Terraform flow above to mount the Ubuntu ISO, configure boot override, and power-cycle the server so the OS installer runs.
- Complete the Ubuntu Desktop installation manually through the iDRAC virtual console (or your preferred remote console).

**In-band (post-install automation)**
1. `iac/setup-scripts/post-os-setup.sh` – installs Enterprise Inference prerequisites, firmware, SSH, certificates, and prepares the environment with required tokens.
2. `iac/setup-scripts/genai-system-setup.sh` – configures system-level dependencies needed by the Enterprise Inference stack.
3. `iac/setup-scripts/genai-owner-setup.sh` – applies owner-specific settings for the Enterprise Inference environment.

Run the scripts from the installed OS with appropriate privileges and required arguments (see each script’s usage header).

## Project Structure

```
iac/
├── README.md
└── os/
    └── ubuntu/
        ├── main.tf                 # Terraform configuration
        ├── variables.tf            # Variable definitions (with defaults)
        ├── terraform.tfvars        # iDRAC and Ubuntu settings (overrides)
        ├── mount-iso.sh            # Mount Ubuntu ISO via Redfish
        └── verify-installation.sh  # Post-installation verification helper
```

## Configuration Files

### `iac/os/ubuntu/main.tf`
Defines the Dell Redfish provider, boot override resource, power management resource, and useful outputs.

### `iac/os/ubuntu/variables.tf`
Declares all input variables, including iDRAC credentials (with environment variable fallbacks) and Ubuntu installation options.

### `iac/os/ubuntu/terraform.tfvars`
Local overrides for iDRAC endpoint/credentials and Ubuntu settings. This file is ignored by git—edit it or use environment variables as described in Quick Start.

### `iac/os/ubuntu/mount-iso.sh`
Shell script that mounts the Ubuntu ISO via the Redfish API. Requires `IDRAC_IP`, `IDRAC_USER`, and `IDRAC_PASS` environment variables.

### `iac/os/ubuntu/verify-installation.sh`
Optional helper script that verifies the server hostname, boot override status, and power state after installation.

## Common Tasks

All commands assume you are inside the Terraform directory:

```bash
cd iac/os/ubuntu
```

### Check Server State

```bash
terraform plan
terraform show
```

### Apply Changes

```bash
terraform apply
```

### View Installation Outputs

```bash
terraform output installation_ready
terraform output installation_config
terraform output verification_commands
```

### Verify Installation after Reboot

```bash
export IDRAC_IP=YOUR_IDRAC_IP
export IDRAC_USER=root
export IDRAC_PASS=your_password
./verify-installation.sh
```