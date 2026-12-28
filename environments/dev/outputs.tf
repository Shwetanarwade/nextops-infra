output "cluster_name" {
  value = module.eks.cluster_name
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "app_deploy_role_arn" {
  description = "Set as AWS_DEPLOY_ROLE_ARN in each app repo's GitHub variables"
  value       = module.app_access.deploy_role_arn
}
