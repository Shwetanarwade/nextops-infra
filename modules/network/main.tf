data "aws_availability_zones" "available" {
  state = "available"
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# Public subnets only, so no NAT gateway is needed (it costs about $33/month).
# Nodes get public IPs, but their security group allows no inbound internet
# traffic. For real production, use private subnets with NAT.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.9"

  name = var.name
  cidr = var.vpc_cidr
  # EKS and the load balancer both need two zones.
  azs            = slice(data.aws_availability_zones.available.names, 0, 2)
  public_subnets = [for i in range(2) : cidrsubnet(var.vpc_cidr, 4, i)]

  enable_nat_gateway      = false
  map_public_ip_on_launch = true
  enable_dns_hostnames    = true

  # The load balancer controller finds subnets by this tag.
  public_subnet_tags = { "kubernetes.io/role/elb" = 1 }
}
