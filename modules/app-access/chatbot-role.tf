# Lets only the chatbot pod call Bedrock, and only these models.
data "aws_region" "current" {}

data "aws_iam_policy_document" "chatbot" {
  statement {
    actions = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream"]
    resources = [
      "arn:aws:bedrock:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:inference-profile/apac.amazon.nova-lite-v1:0",
      # The apac profile can send a request to any region in its group
      "arn:aws:bedrock:*::foundation-model/amazon.nova-lite-v1:0",
      "arn:aws:bedrock:${data.aws_region.current.region}::foundation-model/amazon.titan-embed-text-v2:0",
    ]
  }
  # Bedrock's newer endpoint (bedrock-mantle) has its own permission
  statement {
    actions   = ["bedrock-mantle:CreateInference"]
    resources = ["arn:aws:bedrock-mantle:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:project/*"]
    condition {
      test     = "StringEquals"
      variable = "bedrock-mantle:Model"
      values   = ["openai.gpt-oss-120b"]
    }
  }
}

resource "aws_iam_role" "chatbot" {
  name = "${var.name}-chatbot"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
    }]
  })
}

resource "aws_iam_role_policy" "chatbot" {
  name   = "bedrock"
  role   = aws_iam_role.chatbot.id
  policy = data.aws_iam_policy_document.chatbot.json
}

resource "aws_eks_pod_identity_association" "chatbot" {
  cluster_name    = var.cluster_name
  namespace       = var.namespace
  service_account = "chatbot-service"
  role_arn        = aws_iam_role.chatbot.arn
}
