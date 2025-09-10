# Group-Based Tagging Structure

This Terraform configuration creates VPCs and subnets with group-based tagging for easy identification by your check-in application.

## Tagging Structure

### VPC Tags
Each VPC is tagged with a group range:
- VPC 1: `groups:a-e`
- VPC 2: `groups:f-j`
- VPC 3: `groups:k-o`
- VPC 4: `groups:p-t`
- VPC 5: `groups:u-y`

### Subnet Tags
Each subnet within a VPC is tagged with its specific group letter:
- In VPC 1: `group:a`, `group:b`, `group:c`, `group:d`, `group:e`
- In VPC 2: `group:f`, `group:g`, `group:h`, `group:i`, `group:j`
- And so on...

## Integration with Check-in App

Your check-in application can now:

1. **Assign Groups**: When placing users in groups of 3 and assigning letters a-z, the app knows which VPC each group belongs to
2. **Display VPC Information**: Show users both their group letter and their assigned VPC
3. **Resource Discovery**: Use IBM Cloud APIs to find resources by tags:
   - Find VPC for group 'a': Look for VPC with tag `groups:a-e`
   - Find subnets for group 'a': Look for subnets with tag `group:a`

## Terraform Outputs

The configuration provides these outputs for integration:

- `vpc_details`: Complete VPC information with group ranges
- `subnet_details`: All subnets with their group assignments
- `group_to_vpc_mapping`: Direct mapping of group ranges to VPCs

## Example Usage

```bash
# Plan the infrastructure
terraform plan

# Apply with group tagging
terraform apply

# View group mappings
terraform output group_to_vpc_mapping

# View subnet details
terraform output subnet_details
```

## Resource Structure

- **5 VPCs** (tech-labs-vpc-1 through tech-labs-vpc-5)
- **25 Groups** (a through y, with z reserved for overflow)
- **15 Subnets per VPC** (5 subnets × 3 zones)
- **75 Total Subnets** across all VPCs