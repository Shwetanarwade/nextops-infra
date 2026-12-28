# Set by the pipeline from GitHub variables
variable "region" {
  type = string
}

variable "cluster_admin_arns" {
  description = "IAM user/role ARNs that get cluster-admin (pipeline apply role, your own user)"
  type        = list(string)
}

variable "github_owner" {
  description = "GitHub account that owns the app repos (same as this repo's)"
  type        = string
}

# Set in terraform.tfvars
variable "name" {
  description = "Cluster name, and prefix for all resources"
  type        = string
}

variable "vpc_cidr" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "node_instance_types" {
  type = list(string)
}

variable "node_count" {
  type = number
}

variable "repositories" {
  type = list(string)
}

variable "app_namespace" {
  description = "Kubernetes namespace of the app"
  type        = string
}

variable "app_github_repositories" {
  description = "App repos whose main branch may deploy, without the owner"
  type        = list(string)
}
