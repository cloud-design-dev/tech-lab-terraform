output "vpc_id" {
  description = "ID of the created VPC"
  value       = ibm_is_vpc.main.id
}

output "vpc_name" {
  description = "Name of the created VPC"
  value       = ibm_is_vpc.main.name
}

output "subnet_ids" {
  description = "List of all subnet IDs"
  value       = [for subnet in ibm_is_subnet.main : subnet.id]
}

output "subnets_by_zone" {
  description = "Subnets organized by zone"
  value = {
    for subnet_key, subnet in ibm_is_subnet.main :
    subnet.zone => subnet.id...
  }
}

output "subnets_by_group" {
  description = "Subnets organized by group letter"
  value = {
    for subnet_key, subnet in local.subnet_map :
    subnet.group_letter => {
      subnet_id   = ibm_is_subnet.main[subnet_key].id
      subnet_name = ibm_is_subnet.main[subnet_key].name
      zone        = subnet.zone
      cidr        = subnet.cidr
    }...
  }
}

output "group_range" {
  description = "Group letter range for this VPC"
  value       = "${var.group_start_letter}-${var.group_end_letter}"
}

output "vpc_tags" {
  description = "Tags applied to the VPC"
  value       = ibm_is_vpc.main.tags
}