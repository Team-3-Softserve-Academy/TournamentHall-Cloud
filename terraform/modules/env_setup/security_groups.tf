module "security_group_web" {
  source = "../security_groups"

  name        = "${var.name_prefix}-sg-web-${var.environment}"
  description = "Security group for web instances"
  vpc_id      = aws_vpc.application.id

  ingress_rules = [
    {
      description = "Allow HTTP traffic from the internet"
      ip_protocol = "tcp"
      from_port   = 80
      to_port     = 80
      cidr_ipv4   = "0.0.0.0/0"
    },
    {
      description = "Allow HTTPS traffic from the internet"
      ip_protocol = "tcp"
      from_port   = 443
      to_port     = 443
      cidr_ipv4   = "0.0.0.0/0"
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound traffic"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  ]

  common_tags = var.common_tags
}

module "security_group_app" {
  source = "../security_groups"

  name        = "${var.name_prefix}-sg-app-${var.environment}"
  description = "Security group for application instances"
  vpc_id      = aws_vpc.application.id

  ingress_rules = [
    {
      description                  = "Allow Flask traffic from web instances"
      ip_protocol                  = "tcp"
      from_port                    = 5000
      to_port                      = 5000
      referenced_security_group_id = module.security_group_web.id
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound traffic"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  ]

  common_tags = var.common_tags
}

module "security_group_db" {
  source = "../security_groups"

  name        = "${var.name_prefix}-sg-db-${var.environment}"
  description = "Security group for database and Garage instances"
  vpc_id      = aws_vpc.application.id

  ingress_rules = [
    {
      description                  = "Allow PostgreSQL traffic from application instances"
      ip_protocol                  = "tcp"
      from_port                    = 5432
      to_port                      = 5432
      referenced_security_group_id = module.security_group_app.id
    },
    {
      description                  = "Allow Garage S3 API traffic from application instances"
      ip_protocol                  = "tcp"
      from_port                    = 3900
      to_port                      = 3900
      referenced_security_group_id = module.security_group_app.id
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound traffic"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  ]

  common_tags = var.common_tags
}

module "security_group_consul" {
  source = "../security_groups"

  name        = "${var.name_prefix}-sg-consul-${var.environment}"
  description = "Security group for Consul cluster communication"
  vpc_id      = aws_vpc.application.id

  ingress_rules = [
    {
      description                  = "Allow Consul server RPC communication"
      ip_protocol                  = "tcp"
      from_port                    = 8300
      to_port                      = 8300
      referenced_security_group_id = module.security_group_consul.id
    },
    {
      description                  = "Allow Consul LAN gossip over TCP"
      ip_protocol                  = "tcp"
      from_port                    = 8301
      to_port                      = 8301
      referenced_security_group_id = module.security_group_consul.id
    },
    {
      description                  = "Allow Consul LAN gossip over UDP"
      ip_protocol                  = "udp"
      from_port                    = 8301
      to_port                      = 8301
      referenced_security_group_id = module.security_group_consul.id
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound traffic"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  ]

  common_tags = var.common_tags
}

module "security_group_management" {
  source = "../security_groups"

  name        = "${var.name_prefix}-sg-management-${var.environment}"
  description = "Security group for management access"
  vpc_id      = aws_vpc.application.id

  ingress_rules = [
    {
      description                  = "Allow SSH traffic from Jenkins"
      ip_protocol                  = "tcp"
      from_port                    = 22
      to_port                      = 22
      referenced_security_group_id = var.jenkins_security_group_id
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound traffic"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  ]

  common_tags = var.common_tags
}
