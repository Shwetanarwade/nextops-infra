module "network" {
  source = "../../modules/network"

  name     = var.name
  vpc_cidr = var.vpc_cidr
}

module "eks" {
  source = "../../modules/eks"

  name                = var.name
  kubernetes_version  = var.kubernetes_version
  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.public_subnet_ids
  node_instance_types = var.node_instance_types
  node_count          = var.node_count
  cluster_admin_arns  = var.cluster_admin_arns
}

module "ecr" {
  source = "../../modules/ecr"

  name         = var.name
  repositories = var.repositories
}

module "app_access" {
  source = "../../modules/app-access"

  name                = var.name
  cluster_name        = module.eks.cluster_name
  namespace           = var.app_namespace
  github_owner        = var.github_owner
  github_repositories = var.app_github_repositories
  ecr_repository_arns = module.ecr.repository_arns
}
