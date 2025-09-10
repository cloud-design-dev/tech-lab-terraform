# Create resource group using IBM module
# module "resource_group" {
#   source                       = "terraform-ibm-modules/resource-group/ibm"
#   version                      = "1.3.0"
#   existing_resource_group_name = var.existing_resource_group
# }

# Create VPCs with group tagging
module "vpcs" {
  count  = var.vpc_count
  source = "./modules/vpc"

  name           = "${var.prefix}-vpc-${count.index + 1}"
  vpc_number     = count.index + 1
  resource_group = var.resource_group_id
  region         = var.region
  
  # Calculate group range for this VPC (each VPC gets 5 groups: a-e, f-j, k-o, p-t, u-y)
  group_start_letter = local.group_letters[count.index * var.groups_per_vpc]
  group_end_letter   = local.group_letters[(count.index + 1) * var.groups_per_vpc - 1]
  
  subnet_count_per_zone = var.subnet_count_per_zone
  tags                  = var.tags
}
