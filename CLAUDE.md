# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
This is a Terraform configuration for creating IBM Cloud VPC infrastructure specifically designed for Red Hat OpenShift Kubernetes Service (ROKS) clusters. It creates a complete VPC with subnets, public gateways, and security groups across 3 availability zones.

## Architecture
- **Core Resource**: Single VPC with auto-assigned address prefix management
- **Multi-Zone Design**: Creates resources across all available zones in the specified region (typically 3)
- **Subnet Strategy**: 5 subnets per zone (15 total) with /25 CIDR blocks (128 IPs each)  
- **Connectivity**: Public gateway per zone for outbound internet access
- **Resource Organization**: Uses IBM resource group module for management

## Essential Commands

### Development Workflow
```bash
# Initialize Terraform (first time or after module changes)
terraform init

# Plan deployment
terraform plan

# Apply changes
terraform apply

# Destroy infrastructure
terraform destroy

# Format code
terraform fmt

# Validate configuration
terraform validate
```

### Configuration Setup
```bash
# Copy example variables
cp terraform.tfvars.example terraform.tfvars
```

## Key Files Structure
- `main.tf` - Core VPC, subnet, and gateway resource definitions
- `locals.tf` - Complex subnet CIDR calculations and zone mappings  
- `variables.tf` - Input variable definitions with defaults
- `outputs.tf` - Structured outputs for ROKS cluster integration
- `data.tf` - Data sources for zones and VPC address prefixes
- `versions.tf` - IBM provider configuration

## Important Implementation Details

### CIDR Calculation Logic
The `locals.tf` contains complex logic for dynamic subnet CIDR calculation:
- Uses `data.ibm_is_vpc_address_prefixes.vpc_prefixes` to get auto-assigned zone prefixes
- Calculates subnet CIDRs with `cidrsubnet()` function using /25 subnets
- Flattens zone/subnet structure into iterable maps

### Resource Dependencies
- VPC address prefixes must be created before subnets can calculate CIDRs
- Public gateways depend on VPC creation
- Subnets depend on both VPC and address prefix data

### Output Structure
Outputs are specifically designed for ROKS integration:
- `subnet_ids` - Flat list for cluster creation commands
- `subnets_by_zone` - Organized by zone for multi-zone clusters
- `vpc_address_prefixes` - Shows auto-assigned CIDR ranges

## IBM Cloud Specifics
- Uses IBM provider version ~> 1.60
- Leverages `terraform-ibm-modules/resource-group/ibm` module
- Requires IBM Cloud API key authentication via environment variables or CLI login
- Auto-assigned address prefixes simplify CIDR management but require data sources