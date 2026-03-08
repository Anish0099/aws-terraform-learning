# AWS & Terraform — Hands-On Learning Journey

Mastering AWS fundamentals and Terraform through **10 real-world projects** over 8 weeks.

## Progress Tracker

| Week | Project | Services Covered | Status |
|------|---------|-----------------|--------|
| 1 | **S3 Static Website** | S3, IAM Policy, CloudWatch, SNS | ✅ Done |
| 1 | IAM Multi-User Setup | IAM Users, Groups, Roles, Policies | ⬜ |
| 2 | Custom VPC + EC2 Web Server | VPC, Subnets, EC2, Security Groups | ⬜ |
| 3 | Auto-Scaled Web App | ALB, ASG, Launch Template, CloudWatch | ⬜ |
| 4 | S3 + CloudFront CDN | CloudFront, ACM, Route 53 | ⬜ |
| 5 | Full-Stack Data Layer | RDS, DynamoDB, SSM Parameter Store | ⬜ |
| 6 | Serverless REST API | Lambda, API Gateway, SQS, SNS | ⬜ |
| 7 | Containerized App on ECS | ECR, ECS Fargate, Docker | ⬜ |
| 8 | Monitoring + Capstone | CloudWatch, CloudTrail, Budgets | ⬜ |

## Project Structure

```
.
├── main.tf                  # All resources (heavily commented for learning)
├── variables.tf             # Input variable definitions
├── outputs.tf               # Output values (website URL, ARNs, etc.)
├── terraform.tfvars.example # Example variable values (copy to terraform.tfvars)
├── .gitignore               # Keeps secrets and state out of git
└── website/
    ├── index.html           # Static website homepage
    └── error.html           # Custom 404 error page
```

## Week 1, Project 1: S3 Static Website

### What I Built
A fully functional static website hosted on S3, deployed entirely with Terraform.

### AWS Resources Created
- **S3 Bucket** — with static website hosting enabled
- **Bucket Versioning** — tracks every change to uploaded files
- **Lifecycle Rules** — auto-moves old versions to Glacier after 30 days, deletes after 90
- **Bucket Policy** — IAM policy allowing public read access
- **S3 Objects** — index.html and error.html uploaded via Terraform
- **SNS Topic + Subscription** — notification channel for billing alerts
- **CloudWatch Billing Alarm** — emails me when AWS charges exceed $5

### Terraform Concepts Learned
- `terraform init`, `plan`, `apply`, `destroy` workflow
- Variables (`variable`), outputs (`output`), and `terraform.tfvars`
- Resource dependencies with `depends_on`
- `jsonencode()` for IAM policies
- `filemd5()` for change detection on file uploads
- Multiple providers (ap-south-1 + us-east-1 for billing)

### How to Deploy

```bash
# 1. Clone and configure
git clone https://github.com/anish0099/aws-terraform-learning.git
cd aws-terraform-learning

# 2. Set your variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# 3. Deploy
terraform init
terraform plan
terraform apply

# 4. Visit the website URL from the output!

# 5. ALWAYS destroy when done (Free Tier safety)
terraform destroy
```

### Key Learnings
1. S3 bucket names must be **globally unique** across all AWS accounts
2. Static website hosting requires disabling the default public access block
3. Billing metrics only exist in **us-east-1** — need a provider alias
4. Always use `terraform plan` before `apply` to review changes
5. Never commit `terraform.tfstate` or `terraform.tfvars` to git

## Tools & Versions
- **Terraform**: >= 1.0
- **AWS Provider**: ~> 5.0
- **Region**: ap-south-1 (Mumbai)

## License
MIT — Feel free to use these projects for your own learning.
