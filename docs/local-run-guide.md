# Local Run Guide

This walkthrough will guide you step-by-step through deploying the `terraform-aws-foundation-v1` repository locally on your machine.

## Prerequisites
1. **AWS CLI installed and configured** with your target AWS account credentials. 
   - Test by running `aws sts get-caller-identity`.
2. **Terraform installed** (`~> 1.14.0`).
   - Test by running `terraform version`.
3. **Bash environment** (Git Bash, WSL, or macOS/Linux native) to execute `./bin/tf`.

---

## 🏗️ Step 1: Pick a Globally Unique State Bucket Name
AWS S3 requires bucket names to be *globally unique* across all users. You must decide on a custom name for your state backend, for example: `dev-tf-state-vishal-123`.

1. Open `environments/dev/us-east-1.hcl`.
2. Update the `bucket` attribute to match your chosen custom name:
   ```hcl
   bucket  = "dev-tf-state-vishal-123"
   region  = "us-east-1"
   encrypt = true
   ```
*(Note: You must ensure this matches exactly before moving to the next steps!)*

3. Open `environments/dev/us-east-1.tfvars`. 
   - Double-check your default parameters (like the VPC CIDR `10.0.0.0/16` or AMI configurations).

---

## ⚙️ Step 2: Bootstrap the Remote State Backend
Before running any components, Terraform must physically create the S3 bucket and KMS Key you just declared.

1. Navigate to the `bootstrap/` directory:
   ```bash
   cd bootstrap
   ```
2. Initialize Terraform:
   ```bash
   terraform init
   ```
3. Plan and apply the backend. Pass the **exact same bucket name** you used in the `.hcl` file, and specify an isolated state file using `-state`:
   ```bash
   terraform apply -var="aws_region=us-east-1" -var="state_bucket_name=dev-tf-state-123" -state="dev.terraform.tfstate"
   ```
4. Type `yes` to deploy. Once finished, return to the root directory:
   ```bash
   cd ..
   ```
   
*(Your environment is now fully bootstrapped and ready to deploy components!)*

---

## 🚀 Step 3: Deploy Components using `bin/tf` Wrapper

Return to the root directory where `terraform-aws-foundation-v1` is. **Do not cd into the component directories.**

> [!IMPORTANT]
> **Execution Order is Critical:**
> You must deploy the components in the exact order listed below, because subsequent layers depend on outputs from the previous layers (e.g., Security Groups require the VPC ID; EC2 requires both Subnet IDs and Security Group IDs).

### 1. Deploy the VPC Layer
```bash
./bin/tf -E dev -a us-east-1 -c vpc plan
./bin/tf -E dev -a us-east-1 -c vpc apply
```
*Note: This utilizes the dynamic backend we set up in Step 2. You will see 10-15 resources created including subnets and NAT Gateways. Ensure you copy the output `vpc_id` and `private_subnet_ids` into your `us-east-1.tfvars` file for the next steps.*

### 2. Deploy Security Groups
*(Wait for VPC to finish, and ensure `vpc_id` is updated in `us-east-1.tfvars`)*
```bash
./bin/tf -E dev -a us-east-1 -c security_groups apply
```
*Note: Copy the resulting Security Group IDs into your `us-east-1.tfvars` file for the EC2 step.*

### 3. Deploy Route53
```bash
./bin/tf -E dev -a us-east-1 -c route53 apply
```

### 4. Deploy VPC-SSM Endpoints (Optional but Recommended)
*(Requires `vpc_id`, `subnet_ids`, and potentially `route_table_ids` in `us-east-1.tfvars`)*
```bash
./bin/tf -E dev -a us-east-1 -c vpc-ssm apply
```

### 5. Deploy EC2 Instance
*(Ensure `subnet_id` and `vpc_security_group_ids` are updated in the `instances` map within your `tfvars` before running this step.)*
```bash
./bin/tf -E dev -a us-east-1 -c ec2 apply
```

---

## 🧹 Step 4: Teardown (Destroy)
To avoid AWS charges, clean up the environment when done testing. **Order matters (Reverse of application).**

1. **Destroy EC2:**
   ```bash
   ./bin/tf -E dev -a us-east-1 -c ec2 destroy
   ```
2. **Destroy Route53 & VPC-SSM:**
   ```bash
   ./bin/tf -E dev -a us-east-1 -c route53 destroy
   ./bin/tf -E dev -a us-east-1 -c vpc-ssm destroy
   ```
3. **Destroy Security Groups:**
   ```bash
   ./bin/tf -E dev -a us-east-1 -c security_groups destroy
   ```
4. **Destroy VPC:**
   ```bash
   ./bin/tf -E dev -a us-east-1 -c vpc destroy
   ```

*(Optional)* Destroy Bootstrap state resources:
To delete the S3 state bucket, you must first edit `bootstrap/main.tf` and remove the `lifecycle { prevent_destroy = true }` block. Then run `terraform apply` to push the lifecycle change. Afterward, you can run `terraform destroy` in the `bootstrap/` folder.

---

## 🌍 Managing Multiple Environments (Dev vs Prod)

The way you configure additional environments depends entirely on whether they live in the **same AWS account** or **different AWS accounts**.

### Scenario A: Same AWS Account (Recommended)
You **do not** need to bootstrap another bucket! This architecture separates environments cleanly using directory prefixes inside a single bucket (e.g., `dev/us-east-1/...` vs `prod/us-east-1/...`).

1. Open `environments/prod/us-east-1.hcl`.
2. Enter the **exact same `bucket` name** that you used for `dev`.
3. Deploy components as usual: `./bin/tf -E prod -a us-east-1 -c vpc apply`

### Scenario B: Different S3 Buckets (Separate Backends)
If you want completely separate state buckets (e.g., `dev-state-bucket` and `prod-state-bucket`), you simply need to track the `bootstrap/` state securely using separate local files, rather than Terraform Workspaces.

1. Navigate to the bootstrap folder (you do not need a new workspace):
   ```bash
   cd bootstrap/
   ```
2. Deploy the new backend for Prod by saving its metadata to a `prod.terraform.tfstate` file:
   ```bash
   terraform apply -var="aws_region=us-east-1" -var="state_bucket_name=prod-state-bucket-456" -state="prod.terraform.tfstate"
   ```
3. Map your `environments/prod/us-east-1.hcl` file to this new `prod-state-bucket-456` bucket.
4. *Note: If you ever need to destroy or update the dev bucket later, just append `-state="dev.terraform.tfstate"`. If updating prod, append `-state="prod.terraform.tfstate"`.*
