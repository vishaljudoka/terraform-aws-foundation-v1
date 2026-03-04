# 🏗️ Terraform Foundation (v2)

<div align="center">

**Modular AWS Infrastructure Framework**

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.14-623CE4?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazon-aws)](https://aws.amazon.com/)
[![License](https://img.shields.io/badge/License-MIT-green)]()

*A layered, component-based approach to managing AWS infrastructure as code, completely redesigned for reusability.*

</div>

---

## 📋 Table of Contents

- [Project Overview](#-project-overview)
- [Architecture](#️-architecture)
- [Repository Structure](#️-repository-structure)
- [Prerequisites](#-prerequisites)
- [Getting Started](#-getting-started)
- [Module Dependencies](#-module-dependencies)

---

## 📋 Project Overview

This repository provides a modular **Terraform foundation** for provisioning AWS infrastructure. It is designed to be highly scalable and maintainable by strictly separating **Pure Reusable Modules** from **Environment-Specific Components**.

### ✨ Why Version 2? (The Improvements)
The architecture in `v2` radically reimagines the state management and module encapsulation over legacy templates. The core benefits include:

1. **Native S3 State Locks**: Elimination of legacy DynamoDB lock tables in favor of Terraform 1.14+ Native S3 `use_lockfile=true` mechanic. Infrastructure overhead is heavily reduced.
2. **Public Registry Powered**: Our internal abstractions (`modules/vpc`, `modules/ec2`, etc.) now act strictly as parameter-wrappers for battle-tested [terraform-aws-modules](https://registry.terraform.io/namespaces/terraform-aws-modules). We inherit years of Edge-case handling from the community without writing custom `aws_*` raw resources.
3. **Dynamic State Management**: No more `.template` files for backend. The `bin/tf` pipeline orchestrator dynamically targets a unified bucket utilizing deep paths (`<env>/<alias>/<component>/terraform.tfstate`) without human error.
4. **True Module Reusability**: Components iterate over abstract maps of instances (`var.instances = {}` / `var.security_groups = {}`) rather than individual resources, making scale-out operations native to `.tfvars` modification rather than code editing.
5. **Encapsulated Bootstrapping**: EC2 User Data (`user_data.sh.tpl`) processing is now properly sequestered inside the module logic instead of floating loosely in the component layers.

---

## 🏗️ Architecture

The infrastructure is provisioned in dependent layers:

1.  **Bootstrap**: Sets up the isolated S3 backend and DynamoDB locking table.
2.  **VPC**: Creates the network foundation (Subnets, Route Tables, NAT, IGW).
3.  **Security Groups**: Defines firewall rules (ingress/egress) for various tiers.
4.  **Route53**: Manages public and private hosted zones.
5.  **EC2**: Deploys instances templates via injected User Data.
6.  *Coming Soon: VPC-SSM Endpoints.*

See `docs/architecture.md` for detailed Mermaid diagrams and component breakdowns.

---

## 🗂️ Repository Structure

```text
terraform-aws-foundation-v2/
│
├── bin/                          # Wrapper scripts
│   └── tf                        # Main execution wrapper for dynamic state configuration
│
├── bootstrap/                    # Root module to create S3 state bucket and DynamoDB locks
│
├── modules/                      # Pure Reusable Terraform Modules (NO providers or backends)
│   ├── vpc/
│   ├── security_group/
│   ├── route53/
│   └── ec2/
│
├── components/                   # Live Infrastructure Layers (The "Implementation wrappers")
│   ├── vpc/
│   ├── security_groups/
│   ├── route53/
│   └── ec2/
│
└── environments/                 # Configuration Values ("The Data")
    ├── dev/
    │   ├── us-east-1.tfvars      # Resource definitions
    │   └── us-east-1.hcl         # Backend configuration pointers
    └── prod/ ...
```

---

## 📦 Prerequisites

- **Terraform** >= 1.14.0
- **AWS CLI** configured with appropriate credentials
- **Bash** (for the `./bin/tf` script)

---

## 🚀 Getting Started

> **Local Testing?** See the detailed [Local Run Guide](docs/local-run-guide.md) to test changes locally.

### 1. Configure Environments
Values for deployments live under `environments/<env>/<region>.tfvars`. Make sure your values (like VPC CIDR or instance AMI) are correct.

### 2. Bootstrap State (One-time)
If your initial state doesn't exist, create it:

```bash
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply -var="aws_region=us-east-1" -var="state_bucket_name=my-tf-state-123"
```
Once deployed, copy the outputs to the respective `.hcl` backend files under `environments/`.

### 3. Deploy Components using Wrapper
Use the `tf` wrapper script which dynamically loads `backend-config` based on the environment flag.

**Syntax:** `./bin/tf -E <ENV> -a <REGION> -c <COMPONENT> <ACTION>`

#### Deploy VPC
```bash
./bin/tf -E dev -a us-east-1 -c vpc plan
./bin/tf -E dev -a us-east-1 -c vpc apply
```

#### Deploy Security Groups & Route53
```bash
./bin/tf -E dev -a us-east-1 -c security_groups apply
./bin/tf -E dev -a us-east-1 -c route53 apply
```

#### Deploy EC2 Fleet
```bash
./bin/tf -E dev -a us-east-1 -c ec2 apply
```

---

## 🧩 Module Dependencies

| Component | Depends On | Purpose |
|:---|:---|:---|
| **vpc** | *None* | Network Foundation |
| **security_groups** | vpc | Firewall Rules |
| **route53** | *None* | DNS Zones |
| **vpc-ssm** | vpc, security_groups | Private connectivity to AWS Services |
| **ec2** | vpc, security_groups | Compute Resources with user-data |
