# Data source to get available zones
data "ibm_is_zones" "regional" {
  region = var.region
}

# Create VPC with group range tagging
resource "ibm_is_vpc" "main" {
  name           = var.name
  resource_group = var.resource_group
  tags = concat(var.tags, [
    "groups:${var.group_start_letter}-${var.group_end_letter}"
  ])
}

# Data source for VPC address prefixes (auto-assigned by IBM)
data "ibm_is_vpc_address_prefixes" "vpc_prefixes" {
  vpc = ibm_is_vpc.main.id
}

# Create public gateways for each zone
resource "ibm_is_public_gateway" "main" {
  count          = length(data.ibm_is_zones.regional.zones)
  name           = "${var.name}-pgw-${count.index + 1}"
  resource_group = var.resource_group
  vpc            = ibm_is_vpc.main.id
  zone           = data.ibm_is_zones.regional.zones[count.index]
  tags           = var.tags
}

# Local values for subnet calculations
locals {
  # Get the zones available in the region
  zones = data.ibm_is_zones.regional.zones
  
  # Calculate group letters for this VPC's subnets
  group_letters = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", 
                  "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"]
  
  # Find the starting index for this VPC's group letters
  group_start_index = index(local.group_letters, var.group_start_letter)
  
  # Create a flattened list of subnets with their zone and group assignments
  subnets = flatten([
    for zone_idx, zone in local.zones : [
      for subnet_idx in range(var.subnet_count_per_zone) : {
        zone_index    = zone_idx
        subnet_index  = subnet_idx
        zone          = zone
        # Assign group letter based on subnet index (cycles through the 5 groups for this VPC)
        group_letter  = local.group_letters[local.group_start_index + subnet_idx]
        # New naming format: subnet-zone-ZONE_NUMBER-group-GROUP_LETTER
        name          = "subnet-zone-${zone_idx + 1}-group-${local.group_letters[local.group_start_index + subnet_idx]}"
        # Calculate CIDR - each subnet gets /25 (128 IPs)
        address_prefix = data.ibm_is_vpc_address_prefixes.vpc_prefixes.address_prefixes[zone_idx]
        cidr          = cidrsubnet(data.ibm_is_vpc_address_prefixes.vpc_prefixes.address_prefixes[zone_idx].cidr, 7, subnet_idx)
      }
    ]
  ])
  
  # Create a map for easier reference
  subnet_map = {
    for subnet in local.subnets :
    "${subnet.zone_index}-${subnet.subnet_index}" => subnet
  }
}

# Create subnets with group letter tagging
resource "ibm_is_subnet" "main" {
  for_each = local.subnet_map
  
  name                     = each.value.name
  resource_group          = var.resource_group
  vpc                     = ibm_is_vpc.main.id
  zone                    = each.value.zone
  ipv4_cidr_block         = each.value.cidr
  public_gateway          = ibm_is_public_gateway.main[each.value.zone_index].id
  
  tags = concat(var.tags, [
    "group:${each.value.group_letter}"
  ])
}