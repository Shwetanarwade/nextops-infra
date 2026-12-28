name               = "nextops-dev" # the workflow uses this name too
vpc_cidr           = "10.0.0.0/16"
kubernetes_version = "1.36"

# On AWS's free-tier-eligible list. t3.medium is not.
node_instance_types = ["t3.small"]
node_count          = 2

repositories = ["dashboard", "ingestion-service", "query-service", "chatbot-service"]

app_namespace = "nextops" # the workflow uses this name too
app_github_repositories = [
  "nextops-dashboard",
  "nextops-ingestion-service",
  "nextops-query-service",
  "nextops-database",
  "nextops-chatbot-service",
]
