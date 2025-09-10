# IBM Cloud VPC Infrastructure for ROKS Clusters

This Terraform configuration creates the foundational VPC infrastructure needed for IBM Cloud Red Hat OpenShift Kubernetes Service (ROKS) clusters.

## Architecture

The configuration creates:
- **1 VPC** with auto-assigned address prefix management
- **3 Availability Zones** (based on region)
- **5 Subnets per zone** (15 subnets total)
- **1 Public Gateway per zone** (3 total)
- **Basic security group rules** (ROKS will create its own security groups)
- **IBM Resource Group module** for resource organization

### CIDR Layout

With auto-assigned VPC address prefixes:
- IBM Cloud automatically assigns address prefixes per zone
- Each subnet gets a `/25` CIDR (128 usable IPs)
- 5 subnets per zone carved from the zone's address prefix
- Total: 1,920 usable IP addresses across all subnets (128 × 15)

## Quick Start

1. **Copy the example variables file:**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. **Edit terraform.tfvars with your values:**
   ```hcl
   region         = "us-south"  # or us-east, eu-gb, etc.
   vpc_name       = "your-vpc-name"
   resource_group = "your-resource-group"
   ```

3. **Initialize Terraform:**
   ```bash
   terraform init
   ```

4. **Plan the deployment:**
   ```bash
   terraform plan
   ```

5. **Apply the configuration:**
   ```bash
   terraform apply
   ```

## Configuration Options

### Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `region` | IBM Cloud region | `us-south` | Yes |
| `vpc_name` | Name of the VPC | `roks-vpc` | No |
| `resource_group` | Resource group name | `default` | No |
| `subnet_count_per_zone` | Subnets per zone | `5` | No |
| `subnet_prefix` | Subnet name prefix | `roks-subnet` | No |
| `public_gateway_prefix` | Public gateway prefix | `roks-pgw` | No |
| `tags` | Resource tags | `["terraform", "roks", "vpc"]` | No |

### Supported Regions

- `us-south` (Dallas)
- `us-east` (Washington DC)
- `eu-gb` (London)
- `eu-de` (Frankfurt)
- `jp-tok` (Tokyo)
- `au-syd` (Sydney)

## Outputs

The configuration provides several outputs useful for ROKS cluster creation:

- `vpc_id` - VPC ID for cluster creation
- `subnet_ids` - List of all subnet IDs
- `subnets_by_zone` - Subnets organized by zone
- `zones` - List of availability zones
- `resource_group_id` - Resource group ID
- `vpc_address_prefixes` - Auto-assigned address prefixes by zone

## Using Outputs for ROKS Clusters

The subnet IDs can be used directly in ROKS cluster creation:

```bash
# Example: Create ROKS cluster using the subnets
ibmcloud ks cluster create vpc-gen2 \
  --name my-roks-cluster \
  --version 4.14_openshift \
  --zone us-south-1 \
  --subnet-id $(terraform output -json subnet_ids | jq -r '.[0]') \
  --workers 3 \
  --flavor bx2.4x16 \
  --vpc-id $(terraform output -raw vpc_id)
```

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

## File Structure

```
├── main.tf                    # Main VPC, subnets, and gateway resources
├── variables.tf               # Input variable definitions  
├── locals.tf                  # Local values and computed data
├── outputs.tf                 # Output definitions
├── versions.tf                # Provider requirements
├── terraform.tfvars.example   # Example variable values
└── README.md                  # This file
```

## Notes

- The configuration uses auto-assigned address prefix management for simplicity
- Public gateways are created for all zones to ensure outbound internet connectivity
- Default security group rules allow internal VPC communication
- ROKS clusters will create their own security groups with appropriate rules
- All resources are tagged for easier management and cost tracking
