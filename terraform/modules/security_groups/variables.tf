variable "name" {
  description = "Name of the security group"
  type        = string
}

variable "description" {
  description = "Description of the security group"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the security group will be created"
  type        = string
}

variable "ingress_rules" {
  description = "List of ingress rules"
  type = list(object({
    description                  = string
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    from_port                    = optional(number)
    to_port                      = optional(number)
    referenced_security_group_id = optional(string)
  }))
}

variable "egress_rules" {
  description = "List of egress rules"
  type = list(object({
    description                  = string
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    from_port                    = optional(number)
    to_port                      = optional(number)
    referenced_security_group_id = optional(string)
  }))
}

variable "common_tags" {
  description = "Tags applied to the security group"
  type        = map(string)
}
