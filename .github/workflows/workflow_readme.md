# 🔄 GitHub Actions CI/CD Workflows

This document describes the GitHub Actions workflows available for provisioning and tearing down AWS infrastructure using Terraform.

---

## 📋 Table of Contents

- [Prerequisites](#-prerequisites)
- [Repository Secrets](#-repository-secrets)
- [Deploy Workflow](#-deploy-workflow-deployyml)
- [Destroy Workflow](#-destroy-workflow-destroyyml)
- [Component Dependency Order](#-component-dependency-order)

---

## 🔐 Prerequisites

Before running any workflow, the following **one-time setup** must be completed in your AWS account and GitHub repository.

### 1. Create an OIDC Identity Provider in AWS

GitHub Actions authenticates to AWS using **OpenID Connect (OIDC)** — no long-lived access keys required.

1. Open the **AWS IAM Console → [Identity Providers](https://console.aws.amazon.com/iam/home#/identity_providers)**.
2. Click **Add provider**.
3. Select **OpenID Connect**.
4. Fill in the following:

   | Field        | Value                                          |
   |:-------------|:-----------------------------------------------|
   | Provider URL | `https://token.actions.githubusercontent.com`  |
   | Audience     | `sts.amazonaws.com`                            |

5. Click **Get thumbprint**, then click **Add provider**.

### 2. Create an IAM Role for GitHub Actions

1. Open the **AWS IAM Console → [Roles](https://console.aws.amazon.com/iam/home#/roles)** and click **Create role**.
2. Select **Web identity** as the trusted entity type.
3. Choose the identity provider `token.actions.githubusercontent.com`.
4. Select audience `sts.amazonaws.com`.
5. Click **Next** and attach the required permissions policies:
   - For full infrastructure management: `AdministratorAccess`
   - For a least-privilege approach, create a custom policy covering: `ec2:*`, `vpc:*`, `route53:*`, `s3:*`, `iam:PassRole`, `ssm:*`, `logs:*`, `kms:*`
6. Name the role (e.g., `github-actions-terraform-foundation-role`).
7. Click **Create role**.

### 3. Edit the Role Trust Policy

After the role is created, restrict it to your specific repository:

1. Open the role → **Trust relationships** tab → **Edit trust policy**.
2. Replace the trust policy with the following (update the placeholders):

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Federated": "arn:aws:iam::<AWS_ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"
            },
            "Action": "sts:AssumeRoleWithWebIdentity",
            "Condition": {
                "StringEquals": {
                    "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
                },
                "StringLike": {
                    "token.actions.githubusercontent.com:sub": "repo:<GITHUB_ORG_OR_USER>/<REPO_NAME>:*"
                }
            }
        }
    ]
}
```

| Placeholder              | Example Value                         |
|:-------------------------|:--------------------------------------|
| `<AWS_ACCOUNT_ID>`       | `123456789012`                        |
| `<GITHUB_ORG_OR_USER>`   | `vishaljudoka`                        |
| `<REPO_NAME>`            | `terraform-aws-foundation-v2`         |

> **Tip:** To restrict to only the `main` branch, change the `sub` condition to:
> `"repo:<GITHUB_ORG_OR_USER>/<REPO_NAME>:ref:refs/heads/main"`

---

## 🔑 Repository Secrets

Once the IAM Role is created, add its ARN as a secret in GitHub:

1. Navigate to your GitHub repository → **Settings** → **Secrets and variables** → **Actions**.
2. Click **New repository secret**.
3. Add the following secret:

| Secret Name      | Value                                                              |
|:-----------------|:-------------------------------------------------------------------|
| `AWS_ROLE_ARN`   | `arn:aws:iam::<AWS_ACCOUNT_ID>:role/github-actions-terraform-foundation-role` |

Both workflows below reference this secret automatically via `${{ secrets.AWS_ROLE_ARN }}`.

---

## 🚀 Deploy Workflow (`deploy.yml`)

**Purpose:** Plan or apply infrastructure components — deploy everything at once, or target a single module.

**Trigger:** Manual — `workflow_dispatch` from the **Actions** tab.

### Inputs

| Input         | Required | Default      | Description                                     |
|:--------------|:---------|:-------------|:------------------------------------------------|
| `action`      | Yes      | `plan`       | Terraform action: `plan` or `apply`             |
| `environment` | Yes      | `dev`        | Target environment (e.g., `dev`, `prod`)        |
| `region`      | Yes      | `us-east-1`  | AWS region alias                                |
| `module`      | Yes      | `all`        | Component to target: `all`, `vpc`, `security_groups`, `route53`, `vpc-ssm`, or `ec2` |

### Behavior

- **`module = all`** — Runs all components in the correct dependency order:
  `vpc` → `security_groups` → `route53` → `vpc-ssm` → `ec2`
- **`module = <specific>`** — Runs only the selected component (e.g., `ec2`).
- **`action = plan`** — Safe dry-run; no resources are created or modified.
- **`action = apply`** — Provisions real AWS resources (`-auto-approve`).

### Example Usage

| Scenario                       | action   | module            |
|:-------------------------------|:---------|:------------------|
| Preview all changes            | `plan`   | `all`             |
| Deploy full stack              | `apply`  | `all`             |
| Only plan EC2 changes          | `plan`   | `ec2`             |
| Only apply security groups     | `apply`  | `security_groups` |

---

## 🧹 Destroy Workflow (`destroy.yml`)

**Purpose:** Tear down all infrastructure resources for a given environment in the correct reverse dependency order.

**Trigger:** Manual — `workflow_dispatch` from the **Actions** tab.

### Inputs

| Input         | Required | Default      | Description                              |
|:--------------|:---------|:-------------|:-----------------------------------------|
| `environment` | Yes      | `dev`        | Target environment (e.g., `dev`, `prod`) |
| `region`      | Yes      | `us-east-1`  | AWS region alias                         |

### Destruction Order

Resources are destroyed in **reverse dependency order** to avoid conflicts:

```
ec2 → vpc-ssm → route53 → security_groups → vpc
```

> **Note:** The `vpc-ssm` destroy step uses `continue-on-error: true` so the workflow
> will not fail if VPC-SSM endpoints were never deployed.

---

## 🧩 Component Dependency Order

Understanding the dependency chain is critical for both provisioning and teardown:

```
 Deploy Order (→)                    Destroy Order (←)
 ───────────────                     ─────────────────
 vpc                                 ec2
   └─► security_groups                 └─► vpc-ssm
   └─► route53                         └─► route53
         └─► vpc-ssm                    └─► security_groups
               └─► ec2                    └─► vpc
```

| Component          | Depends On              | Purpose                                     |
|:-------------------|:------------------------|:--------------------------------------------|
| `vpc`              | _None_                  | Network foundation (subnets, IGW, NAT)      |
| `security_groups`  | `vpc`                   | Firewall rules (ingress/egress)             |
| `route53`          | _None_                  | DNS hosted zones and records                |
| `vpc-ssm`          | `vpc`, `security_groups`| Private connectivity to AWS Systems Manager |
| `ec2`              | `vpc`, `security_groups`| Compute instances with user-data            |

---

## ❓ FAQ

**Q: Do I need to create separate IAM roles for deploy and destroy?**
No. Both workflows share the same `AWS_ROLE_ARN` secret. A single IAM role with sufficient permissions handles both operations.

**Q: Can I deploy prod and dev from the same repository?**
Yes. Simply select the target `environment` (`dev` or `prod`) when triggering the workflow. Each environment resolves its own `.hcl` backend config and `.tfvars` parameter file under `environments/<env>/`.

**Q: What Terraform version is required?**
Both workflows pin Terraform to `v1.14.0` using `hashicorp/setup-terraform@v3`.
