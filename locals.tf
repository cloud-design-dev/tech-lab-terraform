# Local values for group letter calculations
locals {
  # Generate alphabet letters a-z for group assignments
  group_letters = [
    "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
    "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"
  ]
  
  # Calculate group assignments for each VPC
  # VPC 0: groups a-e, VPC 1: groups f-j, VPC 2: groups k-o, VPC 3: groups p-t, VPC 4: groups u-y
  vpc_group_mappings = {
    for i in range(var.vpc_count) : i => {
      start_index = i * var.groups_per_vpc
      end_index   = (i + 1) * var.groups_per_vpc - 1
      start_letter = local.group_letters[i * var.groups_per_vpc]
      end_letter   = local.group_letters[(i + 1) * var.groups_per_vpc - 1]
      groups       = slice(local.group_letters, i * var.groups_per_vpc, (i + 1) * var.groups_per_vpc)
    }
  }
}