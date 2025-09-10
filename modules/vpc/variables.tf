variable "name" {
  description = "Name for the VPC"
  type        = string
}

variable "vpc_number" {
  description = "VPC number (1-5) for subnet naming"
  type        = number
}

variable "resource_group" {
  description = "Resource group ID"
  type        = string
}

variable "region" {
  description = "IBM Cloud region"
  type        = string
}

variable "group_start_letter" {
  description = "Starting group letter for this VPC (e.g., 'a')"
  type        = string
}

variable "group_end_letter" {
  description = "Ending group letter for this VPC (e.g., 'e')"
  type        = string
}

variable "subnet_count_per_zone" {
  description = "Number of subnets to create per zone"
  type        = number
  default     = 5
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = list(string)
  default     = []
}