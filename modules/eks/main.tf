module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.31"

  name               = var.name
  kubernetes_version = var.kubernetes_version
  vpc_id             = var.vpc_id
  subnet_ids         = var.subnet_ids

  # GitHub-hosted runners have no fixed IPs, so the API endpoint is public.
  # Access still needs IAM credentials that have an access entry below.
  endpoint_public_access = true

  authentication_mode = "API"
  access_entries = {
    for arn in var.cluster_admin_arns : arn => {
      principal_arn = arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  # Cost savers: no customer KMS key (EKS still encrypts with an AWS-owned
  # key) and no control plane logs in CloudWatch.
  create_kms_key              = false
  encryption_config           = null
  enabled_log_types           = []
  create_cloudwatch_log_group = false

  enable_irsa = false # Pod Identity is used instead

  # Kept to the essentials: a t3.small only has room for 11 pods.
  addons = {
    vpc-cni                = { before_compute = true }
    eks-pod-identity-agent = { before_compute = true }
    kube-proxy             = {}
    coredns                = {}
  }

  eks_managed_node_groups = {
    default = {
      instance_types = var.node_instance_types
      min_size       = var.node_count
      desired_size   = var.node_count
      max_size       = var.node_count + 1 # headroom for rolling node updates
    }
  }
}
