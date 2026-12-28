variable "name" {
  description = "Prefix for the role names"
  type        = string
}

variable "cluster_name" {
  type = string
}

variable "namespace" {
  description = "Kubernetes namespace of the app. Deployments cannot touch any other."
  type        = string
}

variable "github_owner" {
  type = string
}

variable "github_repositories" {
  description = "Repos whose main branch may deploy, without the owner"
  type        = list(string)
}

variable "ecr_repository_arns" {
  description = "Image repositories the deploy role may push to"
  type        = list(string)
}
