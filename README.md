# Terraform AWS Infrastructure Project

A hands-on Infrastructure as Code (IaC) project using Terraform to provision and manage AWS infrastructure. The project demonstrates reusable Terraform modules, environment-specific configurations, secure remote state management, IAM integration, and GitHub Actions CI/CD with AWS OIDC authentication.

## Project Overview

This project provisions a foundational AWS environment using Terraform, with separate development and production configurations.

**Current status:** Terraform configuration validated successfully. Both development and production execution plans completed with no errors. Infrastructure has not yet been deployed using `terraform apply`.

## Architecture

The planned infrastructure includes:

- **Amazon VPC** – Custom virtual private cloud.
- **Public subnet** – Hosts the EC2 instance.
- **Private subnet** – Separate network segment for future private workloads.
- **Internet Gateway** – Provides internet routing for the public subnet.
- **Route tables** – Separate public and private routing configurations.
- **Security Group** – Allows inbound HTTP (80) and HTTPS (443) traffic.
- **Amazon EC2** – Ubuntu 24.04 instance.
- **AWS IAM Role** – Provides EC2 with permissions for Systems Manager.
- **EC2 Instance Profile** – Associates the IAM role with the instance.
- **AWS Systems Manager** – Enables managed instance access without SSH.
- **Encrypted EBS** – Enables root volume encryption.
- **IMDSv2** – Requires token-based instance metadata access.

## Technology Stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| AWS | Cloud infrastructure |
| Amazon VPC | Network isolation |
| Amazon EC2 | Compute |
| Amazon S3 | Remote Terraform state |
| AWS IAM | Identity and access management |
| AWS Systems Manager | Instance management |
| GitHub Actions | CI/CD automation |
| GitHub OIDC | Secure AWS authentication |
| PowerShell | Local command-line workflow |

## Repository Structure

```text
terraform-learning/
├── .github/
│   └── workflows/
│       └── terraform-ci.yml
├── environments/
│   ├── dev.tfvars
│   └── prod.tfvars
├── modules/
│   ├── ec2/
│   │   └── main.tf
│   └── network/
│       └── main.tf
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
└── README.md

Local backend configuration files (excluded from Git):
├── backend-local.hcl
├── backend-dev.hcl
└── backend-prod.hcl
```

## Environment Configuration

The project uses separate variable files for development and production.

| Setting | Development | Production |
|---|---|---|
| Environment | dev | prod |
| EC2 instance | t3.micro | t3.small |
| IAM role | Environment-specific | Environment-specific |
| Instance profile | Environment-specific | Environment-specific |

Terraform input validation restricts the supported environments to `dev` and `prod`, and the supported EC2 instance types to `t3.micro`, `t3.small`, and `t3.medium`.

## Remote State Management

Terraform state is stored remotely in Amazon S3.

The backend configuration includes:

- S3 remote state storage.
- Server-side encryption.
- S3 bucket versioning.
- S3-native state locking using `use_lockfile = true`.
- IAM-controlled access to state files.
- Separate state keys for development and production.

The local backend configuration files are excluded from Git to avoid committing machine-specific settings.

The development and production backend configurations use the following state keys:

| Environment | S3 state key |
|---|---|
| Development | `terraform-learning/dev/terraform.tfstate` |
| Production | `terraform-learning/prod/terraform.tfstate` |

## Security Implementations

Security measures implemented in the Terraform configuration include:

- Least-privilege IAM permissions for deployment activities.
- EC2 IAM role integration with `AmazonSSMManagedInstanceCore`.
- Systems Manager access instead of opening SSH access.
- IMDSv2 enforced on EC2 instances.
- Encrypted EC2 root volumes.
- Restricted inbound security group rules for HTTP and HTTPS.
- Remote state encryption and access controls.
- GitHub OIDC authentication instead of storing long-lived AWS access keys in GitHub Secrets.

## Networking Design and Limitations

- The public subnet has internet routing through an Internet Gateway.
- The private subnet is configured separately for future private workloads.
- A NAT Gateway is not included, avoiding additional ongoing AWS costs.
- Private subnet resources therefore do not have general outbound internet access through a NAT Gateway.

## GitHub Actions and AWS OIDC

The GitHub Actions workflow automates Terraform checks and AWS authentication.

It contains three jobs:

1. **Terraform Format and Validate**
   - Checks Terraform formatting.
   - Initialises Terraform without accessing the remote backend.
   - Validates the configuration.

2. **AWS OIDC Authentication**
   - Authenticates GitHub Actions with AWS using OpenID Connect.
   - Assumes a designated AWS IAM role.
   - Verifies the authenticated AWS identity using STS.

3. **Terraform Remote State Access**
   - Authenticates with AWS using OIDC.
   - Initialises the remote S3 backend.
   - Verifies remote state access using `terraform state list`.

The AWS authentication and remote state verification jobs run on pushes to the `main` branch.

## Running the Project

### Prerequisites

- Terraform CLI (version 1.10 or later).
- AWS CLI.
- An AWS account.
- AWS IAM permissions for the required Terraform operations.
- AWS SSO or another supported AWS authentication method.

### Authenticate with AWS

For local development using AWS IAM Identity Center, log in with both AWS profiles:

```powershell
aws sso login --profile terraform
aws sso login --profile terraform-deploy
$env:AWS_PROFILE = "terraform"
```

The `terraform` profile is used by the AWS provider. The `terraform-deploy` profile is used by the S3 backend configuration files.

### Initialise Terraform

The project uses separate S3 state files for development and production.

The following backend configuration files are stored locally in the project root and excluded from Git:

- `backend-local.hcl`
- `backend-dev.hcl`
- `backend-prod.hcl`

The development and production backend files specify the S3 bucket, region, state key, encryption, state locking, and AWS profile.

**Development:**

```powershell
terraform init -reconfigure -backend-config="backend-dev.hcl"
```

**Production:**

```powershell
terraform init -reconfigure -backend-config="backend-prod.hcl"
```

Use only the backend configuration for the environment you intend to work with.

The `-reconfigure` option selects the specified backend configuration without automatically migrating state from the previously configured backend.

### Validate Configuration

```powershell
terraform fmt -check -recursive
terraform validate
```

### Review Development Plan

Initialise the development backend first, then run:

```powershell
terraform plan -var-file="environments/dev.tfvars"
```

### Review Production Plan

Initialise the production backend first, then run:

```powershell
terraform plan -var-file="environments/prod.tfvars"
```

Always ensure that the selected backend and variable file refer to the same environment.

Review the execution plan before considering any deployment.

**Important:** Running `terraform plan` previews proposed infrastructure changes. It does not create or modify AWS infrastructure.

## Learning Outcomes

Through this project, I gained practical experience with:

- Terraform configuration, variables, outputs, locals and functions.
- Terraform modules and reusable infrastructure.
- Data sources and resource dependencies.
- Terraform state management and remote backends.
- Development and production configurations.
- AWS networking and VPC architecture.
- EC2 provisioning and IAM role integration.
- AWS Systems Manager.
- Infrastructure security hardening.
- Git and GitHub version control.
- GitHub Actions automation.
- AWS OIDC authentication and temporary credentials.

## Project Status

- [x] Terraform configuration and validation.
- [x] Reusable EC2 and networking modules.
- [x] Development and production configurations.
- [x] S3 remote state and state locking.
- [x] IAM role and Systems Manager integration.
- [x] EC2 security hardening.
- [x] GitHub Actions CI workflow.
- [x] AWS OIDC authentication.
- [x] Successful development and production plans.

Infrastructure deployment is intentionally not included in the current project completion status.

---

**Built as a hands-on AWS and Terraform learning project.**