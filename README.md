# Guild DevOps Engineering Take-Home Challenge

This repository contains my submission for the **Guild Engineering DevOps Take-Home Challenge**.  
The goal is to define a reusable, standardized deployment pattern for AWS Lambda services using **Terraform** and **GitHub Actions**.

---

## Overview

This project demonstrates a production-ready example of:

- **Infrastructure as Code (IaC)** using Terraform  
- **CI/CD automation** with GitHub Actions  
- **Serverless compute** (AWS Lambda + API Gateway v2 HTTP API)  
- **Secure IAM roles** and least-privilege permissions  
- **Operational readiness** — logging, observability, environment config  
- **Extensibility** — reusable module pattern for future services  

---

## Architecture

┌────────────────────────────┐
│ GitHub Actions (CI/CD)     │
│ └── Lint → Package → Deploy│
└────────────┬───────────────┘
│
OIDC Role Assume
│
┌────────────▼───────────────┐
│ AWS Account (us-west-2)    │
│                            │
│  ┌──────────────────────┐  │
│  │ Lambda Function      │  │
│  │  handler.py          │  │
│  └────────┬─────────────┘  │
│           │                │
│  ┌────────▼─────────────┐  │
│  │ API Gateway (HTTP)   │  │
│  └──────────────────────┘  │
│                            │
│  CloudWatch Logs + Metrics │
└────────────────────────────┘

---

## Repository Structure

.
├── .github/
│   └── workflows/
│       └── deploy.yml        # CI/CD workflow (package + plan + deploy)
│
├── iac/
│   ├── main.tf               # Root Terraform config (module usage)
│   ├── variables.tf          # Root variables (region, service_name)
│   ├── outputs.tf            # Output definitions
│   ├── versions.tf           # Terraform + provider versions
│   └── modules/
│       └── lambda_api/
│           ├── main.tf       # Lambda + API Gateway module
│           ├── variables.tf  # Module inputs
│           └── outputs.tf    # Module outputs
│
├── src/
│   └── handler.py            # Simple Hello World Lambda
│
└── README.md

---

## Deployment Instructions

### 1. Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.6.0  
- [AWS CLI](https://aws.amazon.com/cli/) configured with an IAM user or OIDC role  
- [Python 3.12+](https://www.python.org/downloads/)  
- AWS credentials available via `aws configure` or environment variables  

---

### 2. Initialize Terraform
```bash
cd iac
terraform init
terraform workspace new nonprod || terraform workspace select nonprod
terraform plan -var="service_name=guild-hello"
terraform apply -auto-approve


⸻

3. Output

After apply completes, Terraform outputs:

Outputs:

api_url = "https://xxxxxx.execute-api.us-west-2.amazonaws.com/nonprod/"

Visit that URL to see:

{
  "ok": true,
  "service": "guild-hello",
  "region": "us-west-2"
}


⸻

CI/CD Pipeline (GitHub Actions)
	•	Trigger: On every push to main
	•	Steps:
	1.	Lint & package Lambda code
	2.	Configure AWS OIDC credentials
	3.	Run terraform plan for validation
	4.	Auto-apply on main branch

Secrets required in repository:
	•	DEPLOY_ROLE_ARN → ARN of IAM role for GitHub OIDC deployment
	•	(Optional) AWS_REGION override (defaults to us-west-2)

⸻

Security and IAM
	•	Uses least-privilege IAM for Lambda execution role
	•	Scoped permissions:
	•	logs:* for CloudWatch
	•	ssm:GetParameter, secretsmanager:GetSecretValue (read-only)
	•	lambda:InvokeFunction for API Gateway
	•	Lambda runs with no inline credentials; environment variables are passed securely.

⸻

Operational Notes
	•	Logging: Structured JSON logs in CloudWatch
	•	Metrics: Lambda metrics auto-collected (invocations, errors, duration)
	•	Lifecycle: Supports provisioned concurrency scaling (optional)
	•	Extendable: Any service can reuse iac/modules/lambda_api

⸻

Reusability Example

To add a new Lambda service:

module "user_service" {
  source   = "./modules/lambda_api"
  name     = "guild-user-api"
  zip_path = "../dist/user.zip"
  env = {
    SERVICE_NAME = "guild-user-api"
    LOG_LEVEL    = "INFO"
  }
  tags = {
    service = "user"
    env     = terraform.workspace
  }
}
