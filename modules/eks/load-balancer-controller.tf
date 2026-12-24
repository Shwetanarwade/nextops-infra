# AWS permissions for the AWS Load Balancer Controller, which turns Ingress
# objects into ALBs. The pipeline installs the controller itself with Helm.
# The policy file is upstream's, for the chart version pinned in the workflow.
resource "aws_iam_policy" "lbc" {
  name   = "${var.name}-load-balancer-controller"
  policy = file("${path.module}/policies/aws-load-balancer-controller-v3.8.0.json")
}

resource "aws_iam_role" "lbc" {
  name = "${var.name}-load-balancer-controller"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lbc" {
  role       = aws_iam_role.lbc.name
  policy_arn = aws_iam_policy.lbc.arn
}

resource "aws_eks_pod_identity_association" "lbc" {
  cluster_name    = module.eks.cluster_name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = aws_iam_role.lbc.arn
}
