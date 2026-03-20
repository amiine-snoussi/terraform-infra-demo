# terraform-infra-demo

Infrastructure-as-Code deployment for [fleetlane-lite](https://github.com/amiine-snoussi/fleetlane-lite) on AWS Free Tier using Terraform.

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

## Clean Up

```bash
terraform destroy
```

## Project Structure

```
.
├── main.tf                    # Provider, security group, EC2 instance
├── variables.tf               # Input variables with validation
├── outputs.tf                 # Useful output values
├── terraform.tfvars.example   # Example configuration
├── scripts/
│   └── userdata.sh            # EC2 bootstrap (Docker + app deploy)
├── .gitignore
└── README.md
```

## Related Projects

| Project | Description |
|---------|-------------|
| [fleetlane-lite](https://github.com/amiine-snoussi/fleetlane-lite) | FastAPI app with Docker, nginx, GitHub Actions CI, Prometheus + Grafana |
| [bash-sysadmin-toolkit](https://github.com/amiine-snoussi/bash-sysadmin-toolkit) | 5 production-ready Bash scripts for Linux sysadmin tasks |

## Author

**Amine Snoussi** — CS graduate, Université du Québec à Montréal (UQAM)

- GitHub: [@amiine-snoussi](https://github.com/amiine-snoussi)
