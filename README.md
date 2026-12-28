# nextops-infra

Low-cost AWS infrastructure for practising with NextOps on EKS. One environment: `dev`.

| Path | Purpose |
|---|---|
| `bootstrap/` | Run once by hand: state bucket, GitHub OIDC provider, plan and apply roles |
| `modules/network` | VPC with 2 public subnets, no NAT gateway |
| `modules/eks` | EKS cluster, 2 nodes, load balancer controller permissions |
| `modules/ecr` | One image repository per service |
| `modules/app-access` | Role the app repos deploy with, and Bedrock access for the chatbot |
| `environments/dev` | Calls the modules. Settings are in `terraform.tfvars` |
| `.github/workflows/infra.yml` | The pipeline |

There is no RDS: PostgreSQL runs as a pod, deployed with the application. Its data is lost
when the environment is destroyed.

## Setup

1. Create a GitHub repo for this folder. Do not push yet.
2. Run the bootstrap with AWS credentials that can create IAM roles and S3 buckets:

   ```
   cd bootstrap
   terraform init
   terraform apply -var="github_repository=<owner>/<repo>"
   ```

   If the account already has the GitHub OIDC provider, add `-var="create_oidc_provider=false"`.
   Bootstrap state stays on your machine (`bootstrap/terraform.tfstate`, git-ignored). Keep it.

3. In GitHub, under Settings > Secrets and variables > Actions > **Variables**, add the four
   bootstrap outputs (`AWS_REGION`, `TF_STATE_BUCKET`, `AWS_PLAN_ROLE_ARN`, `AWS_APPLY_ROLE_ARN`), plus:

   `CLUSTER_ADMIN_ARNS` = `["<AWS_APPLY_ROLE_ARN>","<your IAM user ARN>"]`

   The apply role must be in the list, or the pipeline cannot install the controller.

4. Under Settings > Environments, create `dev`. Optionally add yourself as a required reviewer
   (private repos need a paid GitHub plan for that).
5. Push to `main`. This only validates and plans; it creates nothing.

## Each practice session

1. **Start:** Actions > infra > Run workflow > `apply`.
2. Connect: `aws eks update-kubeconfig --name nextops-dev`
3. **Finish:** Run workflow > `destroy`, and type `nextops-dev`. Charges continue until this is done,
   so check that the run succeeded. It also deletes the images in ECR.

Running `environments/dev` on your own machine needs Terraform 1.11 or newer.
