output "vpc_details" {
  description = "Details of all VPCs with their group assignments"
  value = {
    for i, vpc in module.vpcs : 
    "vpc-${i + 1}" => {
      vpc_id      = vpc.vpc_id
      vpc_name    = vpc.vpc_name
      group_range = vpc.group_range
      vpc_tags    = vpc.vpc_tags
    }
  }
}

output "subnet_details" {
  description = "All subnets with their group assignments"
  value = flatten([
    for i, vpc in module.vpcs : [
      for group_letter, subnets in vpc.subnets_by_group : [
        for subnet in subnets : {
          vpc_name     = vpc.vpc_name
          vpc_id       = vpc.vpc_id
          group_letter = group_letter
          subnet_id    = subnet.subnet_id
          subnet_name  = subnet.subnet_name
          zone         = subnet.zone
          cidr         = subnet.cidr
        }
      ]
    ]
  ])
}

output "group_to_vpc_mapping" {
  description = "Mapping of group letters to their assigned VPC"
  value = {
    for i, vpc in module.vpcs :
    vpc.group_range => {
      vpc_name = vpc.vpc_name
      vpc_id   = vpc.vpc_id
    }
  }
}

# Legacy outputs for backward compatibility
output "all_vpc_ids" {
  description = "List of all VPC IDs"
  value       = [for vpc in module.vpcs : vpc.vpc_id]
}

output "all_subnet_ids" {
  description = "Flat list of all subnet IDs across all VPCs"
  value       = flatten([for vpc in module.vpcs : vpc.subnet_ids])
}