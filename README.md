# Terraform Advanced: Modules, Multi-Environment & CI/CD

An advanced Terraform project building on a basic remote-state setup — introducing reusable modules, isolated dev/prod environments, and a GitHub Actions CI/CD pipeline with a manual approval gate for production.

## What this project demonstrates

- **Modules** — EC2 + security group logic extracted into a reusable `web-server` module instead of duplicated code
- **Multi-environment setup** — separate `dev` and `prod` environments, same module, different input values
- **Isolated remote state** — one S3 bucket, separate state file keys per environment (`env/dev/terraform.tfstate`, `env/prod/terraform.tfstate`)
- **CI/CD pipeline** — GitHub Actions runs `terraform plan` on pull requests, auto-applies to `dev` on merge, and requires manual approval before applying to `prod`

## Architecture


                 ┌─────────────────────┐
                 │  modules/web-server  │
                 │ (security group, EC2,│
                 │  NGINX bootstrap)    │
                 └─────────┬───────────┘
                ┌──────────┴──────────┐
                │                     │
       ┌────────▼────────┐  ┌─────────▼────────┐
       │ environments/dev │  │ environments/prod │
       │  t2.micro        │  │  t2.micro          │
       └────────┬────────┘  └─────────┬─────────┘
                │                     │
    env/dev/terraform.tfstate   env/prod/terraform.tfstate
                └──────────┬──────────┘
                   S3 bucket + DynamoDB
                      (shared backend)



## CI/CD workflow

- **Pull request opened →** `terraform plan` runs for both `dev` and `prod`, so reviewers see proposed changes before merging
- **Merge to `main` →** `dev` applies automatically
- **`prod` apply →** waits for manual approval via a GitHub Environment protection rule before running

This mirrors a common real-world pattern: fast iteration in dev, a deliberate human checkpoint before touching production.

## Project structure


.
├── modules/
│ └── web-server/ # Reusable module: security group + EC2 + NGINX bootstrap
│ ├── main.tf
│ ├── variables.tf
│ ├── outputs.tf
│ └── userdata.sh
├── environments/
│ ├── dev/
│ │ ├── main.tf # Calls the module with dev-specific values
│ │ ├── variables.tf
│ │ ├── terraform.tfvars
│ │ └── backend.tf # State key: env/dev/terraform.tfstate
│ └── prod/
│ ├── main.tf
│ ├── variables.tf
│ ├── terraform.tfvars
│ └── backend.tf # State key: env/prod/terraform.tfstate
├── .github/
│ └── workflows/
│ └── terraform.yml # Plan on PR, apply on merge, prod gated by approval
└── config.sh # Creates the shared S3 bucket + DynamoDB table (run once)


## Prerequisites

- AWS account with an IAM user for local work, and a **separate, scoped-down IAM user** for CI/CD (S3, DynamoDB, EC2 permissions only)
- AWS CLI and Terraform installed locally
- A GitHub repo with:
  - `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` set as repository secrets
  - Two GitHub Environments: `dev` (no protection rules) and `prod` (required reviewers enabled)

## How to run locally

1. **Create the shared backend infrastructure:**
```bash
   chmod u+x config.sh
   ./config.sh
```

2. **Deploy an environment:**
```bash
   cd environments/dev   # or environments/prod
   terraform init
   terraform plan
   terraform apply --auto-approve
```

## How the pipeline runs

1. Create a feature branch, make a change, open a PR into `main`
2. Review the `plan-dev` and `plan-prod` job output in the PR checks
3. Merge — `apply-dev` runs automatically
4. Go to the Actions tab → approve the pending `apply-prod` deployment when ready

## Why isolate state by key instead of by bucket?

Using one S3 bucket with different state file keys (`env/dev/...`, `env/prod/...`) keeps backend management simple while still fully isolating each environment's state — a common, lower-overhead alternative to maintaining separate buckets per environment.

## Cleanup

```bash
cd environments/dev && terraform destroy --auto-approve
cd ../prod && terraform destroy --auto-approve
```
Then remove the shared backend (S3 bucket + DynamoDB table) via a `delete.sh` script, following the same pattern as the [basic version of this project](https://github.com/Rushabh-Satarkar/Terraform-Remote-State-Project).

## Tech used

- Terraform (modules, remote state, workspaces via directory-per-environment)
- AWS (EC2, S3, DynamoDB, IAM)
- GitHub Actions (CI/CD, environment protection rules)
- NGINX, Bash

## Screenshots

*(add: PR showing plan-dev/plan-prod checks, and the prod approval gate in Actions)*



