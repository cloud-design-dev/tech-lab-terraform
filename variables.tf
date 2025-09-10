variable "ibmcloud_api_key" {
  description = "IBM Cloud API key"
  type        = string
  sensitive   = true
}

variable "resource_group_id" {}

variable "region" {
  description = "IBM Cloud region"
  type        = string
  default     = "ca-tor"
}

variable "existing_resource_group" {
  description = "Name of existing resource group to use"
  type        = string
  default     = "Default"
}

variable "prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "tech-labs"
}

variable "vpc_count" {
  description = "Number of VPCs to create (should be 5 for a-z group coverage)"
  type        = number
  default     = 5
}

variable "groups_per_vpc" {
  description = "Number of groups (letters) assigned to each VPC"
  type        = number
  default     = 5
}

variable "subnet_count_per_zone" {
  description = "Number of subnets to create per zone in each VPC"
  type        = number
  default     = 5
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = list(string)
  default     = ["terraform", "roks", "vpc"]
}