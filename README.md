# terraform-infra-demo

Infrastructure-as-Code deployment for [fleetlane-lite](https://github.com/amiine-snoussi/fleetlane-lite) on AWS Free Tier using Terraform.

## Portfolio Review Summary

This project is already strong for a junior/intermediate DevOps portfolio:

- **Infrastructure design is logical and explainable**: one EC2 host runs app + observability stack, security group rules are split by purpose, and outputs map directly to ways a reviewer can verify deployment.
- **Variables are clear**: defaults are sensible for demo usage, with validation for `environment` and sensitive handling for SSH key material.
- **README clarity is good**: it explains what gets deployed and the security decisions (IMDSv2, encryption, scoped ingress).

The sections below make interview talking points more explicit and provide production-style structure examples used by popular Terraform repositories.

## Architecture

```
┌─────────────────────────────────────────────────┐
│  AWS (ca-central-1)                             │
│                                                 │
│  ┌───────────────────────────────────────────┐  │
│  │  EC2 · t2.micro · Ubuntu 22.04            │  │
│  │                                           │  │
│  │  ┌─────────┐  ┌──────────┐  ┌─────────┐  │  │
│  │  │  nginx   │  │Prometheus│  │ Grafana │  │  │
│  │  │  :80     │  │  :9090   │  │  :3000  │  │  │
│  │  └────┬─────┘  └──────────┘  └─────────┘  │  │
│  │       │                                    │  │
│  │  ┌────▼──────────────────┐                 │  │
│  │  │  FastAPI (Docker)     │                 │  │
│  │  │  fleetlane-lite       │                 │  │
│  │  └───────────────────────┘                 │  │
│  └───────────────────────────────────────────┘  │
│                                                 │
│  Security Group                                 │
│  ├── :22   SSH (restricted)                     │
│  ├── :80   HTTP (public)                        │
│  ├── :443  HTTPS (public)                       │
│  ├── :3000 Grafana (restricted)                 │
│  └── :9090 Prometheus (restricted)              │
└─────────────────────────────────────────────────┘
```

## What This Deploys

| Resource         | Details                                |
|------------------|----------------------------------------|
| EC2 Instance     | t2.micro (free-tier), Ubuntu 22.04 LTS |
| Security Group   | Granular ingress rules per service     |
| Key Pair         | SSH access with your public key        |
| Root Volume      | 20 GB gp3, encrypted                  |
| User Data        | Auto-installs Docker, clones & runs app|

## Why This Design

- **Interview-friendly architecture**: demonstrates compute, networking, bootstrapping, and observability in a single deployment.
- **Free-tier conscious**: default `t2.micro` and simple topology keep costs low for demos.
- **Security-first defaults**: encrypted root disk, IMDSv2 required, and configurable CIDR allowlists for SSH/monitoring.
- **Fast evaluator experience**: `terraform output` gives immediate URLs and SSH command without extra lookup steps.

## Variable File Organization

Current setup supports quick onboarding with `terraform.tfvars.example`.  
For cleaner environment management (common in popular Terraform modules), this repo now also includes environment-scoped examples:

- `environments/demo.tfvars.example`
- `environments/prod.tfvars.example`

Use them with:

```bash
terraform plan -var-file=environments/demo.tfvars.example
terraform apply -var-file=environments/demo.tfvars.example
```

## Security Highlights

- **IMDSv2 enforced** — instance metadata requires token-based access
- **Encrypted root volume** — EBS encryption enabled by default
- **Granular security group rules** — each port in its own rule with descriptions
- **SSH/monitoring CIDR restriction** — configurable IP allowlists
- **Sensitive variables marked** — Terraform won't log SSH keys

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- AWS account (free tier eligible)
- AWS CLI configured (`aws configure`)
- SSH key pair

## Quick Start

```bash
# Clone
git clone https://github.com/amiine-snoussi/terraform-infra-demo.git
cd terraform-infra-demo

# Configure
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — add your SSH public key

# Deploy
terraform init
terraform plan
terraform apply

# Access
terraform output app_url        # FastAPI
terraform output grafana_url    # Grafana dashboard
terraform output ssh_command    # SSH into instance
```

### Example `terraform output`

```txt
app_url = "http://3.98.123.45"
grafana_url = "http://3.98.123.45:3000"
prometheus_url = "http://3.98.123.45:9090"
public_dns = "ec2-3-98-123-45.ca-central-1.compute.amazonaws.com"
ssh_command = "ssh -i ~/.ssh/fleetlane ubuntu@3.98.123.45"
```

## Clean Up

```bash
terraform destroy
```

## Project Structure

```
.
├── environments/
│   ├── demo.tfvars.example      # Demo profile variables
│   └── prod.tfvars.example      # Production-style profile variables
├── main.tf                    # Provider, security group, EC2 instance
├── variables.tf               # Input variables with validation
├── outputs.tf                 # Useful output values
├── terraform.tfvars.example   # Example configuration
├── scripts/
│   └── userdata.sh            # EC2 bootstrap (Docker + app deploy)
├── .gitignore
└── README.md
```

## Comparison with Popular Terraform Modules

Compared to well-known community modules, this repo now has a clearer portfolio narrative, but still intentionally stays lightweight.

Popular modules often add:

- **Environment layering** (`env/*.tfvars`, remote state per workspace/account)
- **Opinionated reusable modules** (`modules/network`, `modules/compute`) instead of single-root resources
- **Automated validation pipelines** (format/validate/security scan in CI)

This project keeps a flat structure to stay easy to read in interviews, while showing the same core practices.

## 3 Improvements to Become Interview-Ready

1. **Split into reusable internal modules**  
   Extract security group + EC2 into `modules/` to demonstrate composition and reusability.

2. **Add remote state and environment isolation**  
   Configure S3 backend + DynamoDB lock table and document `demo/staging/prod` deployment flow.

3. **Add Terraform CI quality gates**  
   Run `fmt`, `validate`, `tflint`, and `tfsec`/Checkov in GitHub Actions to show production-grade IaC governance.

## Related Projects

| Project | Description |
|---------|-------------|
| [fleetlane-lite](https://github.com/amiine-snoussi/fleetlane-lite) | FastAPI app with Docker, nginx, GitHub Actions CI, Prometheus + Grafana |
| [bash-sysadmin-toolkit](https://github.com/amiine-snoussi/bash-sysadmin-toolkit) | 5 production-ready Bash scripts for Linux sysadmin tasks |

## Author

**Amine Snoussi** — CS graduate, Université du Québec à Montréal (UQAM)

- GitHub: [@amiine-snoussi](https://github.com/amiine-snoussi)
