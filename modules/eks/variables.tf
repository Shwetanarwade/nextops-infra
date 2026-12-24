variable "name" {
  description = "Cluster name"
  type        = string
}

variable "kubernetes_version" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "node_instance_types" {
  type = list(string)
}

variable "node_count" {
  type = number
}

variable "cluster_admin_arns" {
  description = "IAM user/role ARNs that get cluster-admin"
  type        = list(string)
}
