resource "aws_security_group" "this" {
  name        = var.name
  description = var.description
  vpc_id      = var.vpc_id

  tags = merge(var.common_tags, {
    Name = var.name
  })
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  count = length(var.ingress_rules)

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = var.ingress_rules[count.index].referenced_security_group_id
  cidr_ipv4                    = var.ingress_rules[count.index].cidr_ipv4

  from_port   = var.ingress_rules[count.index].from_port
  to_port     = var.ingress_rules[count.index].to_port
  ip_protocol = var.ingress_rules[count.index].ip_protocol

  description = var.ingress_rules[count.index].description
}

resource "aws_vpc_security_group_egress_rule" "this" {
  count = length(var.egress_rules)

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = var.egress_rules[count.index].referenced_security_group_id
  cidr_ipv4                    = var.egress_rules[count.index].cidr_ipv4

  from_port   = var.egress_rules[count.index].from_port
  to_port     = var.egress_rules[count.index].to_port
  ip_protocol = var.egress_rules[count.index].ip_protocol

  description = var.egress_rules[count.index].description
}
